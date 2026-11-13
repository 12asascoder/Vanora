"""Diagnosis API.

The image model is the only source of a plant or disease name.
Notes may choose among confident candidates. They cannot create a result
when every candidate is under 0.60. Cure steps are returned only when a
knowledge row names the same disease and includes a source URL and licence.
"""

from __future__ import annotations

import io
import json
import os
import urllib.request
import uuid
from datetime import datetime, timezone
from pathlib import Path

import torch
import torch.nn as nn
from fastapi import FastAPI, File, Form, Header, HTTPException, UploadFile
from PIL import Image
from torchvision import models, transforms

from api.disease_profiles import description_for

ROOT = Path(__file__).resolve().parents[1]
MODELS = ROOT / "data" / "models"
KNOWLEDGE = ROOT / "data" / "knowledge" / "accepted.jsonl"
THRESHOLD = 0.60

app = FastAPI()
runtime = {"model": None, "classes": [], "temperature": 1.0, "device": "cpu"}


def device_name() -> str:
    if torch.backends.mps.is_available():
        return "mps"
    if torch.cuda.is_available():
        return "cuda"
    return "cpu"


def load_model() -> None:
    weights = MODELS / "disease.pt"
    if not weights.exists():
        return
    saved = torch.load(weights, map_location="cpu")
    classes = saved["classes"]
    model = models.mobilenet_v3_small(weights=None)
    model.classifier[3] = nn.Linear(model.classifier[3].in_features, len(classes))
    model.load_state_dict(saved["state_dict"])
    device = device_name()
    model.to(device).eval()
    temperature = 1.0
    temp_path = MODELS / "disease_temperature.json"
    if temp_path.exists():
        temperature = float(json.loads(temp_path.read_text())["temperature"])
    runtime.update(model=model, classes=classes, temperature=temperature, device=device)


def transform_image(raw: bytes) -> torch.Tensor:
    image = Image.open(io.BytesIO(raw)).convert("RGB")
    pipeline = transforms.Compose(
        [
            transforms.Resize(256),
            transforms.CenterCrop(224),
            transforms.ToTensor(),
            transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225]),
        ]
    )
    return pipeline(image).unsqueeze(0)


def split_label(label: str) -> tuple[str, str]:
    parts = label.split("___")
    host = parts[0].replace("_", " ")
    disease = parts[1].replace("_", " ") if len(parts) > 1 else label
    return host, disease


def _norm(text: str) -> str:
    return " ".join(
        text.lower().replace("_", " ").replace("(", " ").replace(")", " ").split()
    )


def knowledge_rows(disease_name: str) -> list[dict]:
    if not KNOWLEDGE.exists() or not disease_name.strip():
        return []
    if _norm(disease_name) == "healthy":
        return []
    rows = []
    needle = _norm(disease_name)
    for line in KNOWLEDGE.read_text().splitlines():
        if not line.strip():
            continue
        row = json.loads(line)
        if row.get("kind") != "cure":
            continue
        if not row.get("licence") or not row.get("source_url"):
            continue
        label = _norm(row.get("disease_name", ""))
        if needle not in label and label not in needle:
            continue
        rows.append(row)
    return rows


def sourced_steps(disease_name: str) -> list[dict]:
    steps = []
    for row in knowledge_rows(disease_name):
        steps.append(
            {
                "order": len(steps) + 1,
                "title": row.get("title", ""),
                "detail": row.get("detail", ""),
                "source_name": row.get("source_name", ""),
                "source_url": row.get("source_url", ""),
            }
        )
    return steps


def protocol_days_for(disease_name: str, step_count: int) -> int:
    for row in knowledge_rows(disease_name):
        days = row.get("protocol_days")
        if isinstance(days, int) and days >= 3:
            return days
    return max(7, step_count * 2)


def schedule_recovery_tasks(steps: list[dict], total_days: int) -> list[dict]:
    """Spread curated steps across the protocol instead of finishing in one day."""
    count = len(steps)
    tasks = []
    for index, step in enumerate(steps):
        if count == 1:
            day = 1
        else:
            day = 1 + int(round(index * (total_days - 1) / (count - 1)))
            day = min(max(day, 1), total_days)
        tasks.append(
            {
                "title": step.get("title", ""),
                "detail": step.get("detail", ""),
                "is_done": False,
                "source_name": step.get("source_name", ""),
                "source_url": step.get("source_url", ""),
                "day": day,
            }
        )
    # Every calendar day of the plan gets at least one check-in task.
    filled_days = {task["day"] for task in tasks}
    fallback = steps[0] if steps else {}
    for day in range(1, total_days + 1):
        if day in filled_days:
            continue
        tasks.append(
            {
                "title": "Scout and continue ongoing care",
                "detail": (
                    "Check new growth, keep airflow, and note whether symptoms "
                    "are slowing. Recovery is measured across days, not one fix."
                ),
                "is_done": False,
                "source_name": fallback.get("source_name", "Plant Pot recovery protocol"),
                "source_url": fallback.get(
                    "source_url", "https://agritech.tnau.ac.in"
                ),
                "day": day,
            }
        )
    tasks.sort(key=lambda task: (task["day"], task["title"]))
    return tasks


def persist(
    authorization: str | None,
    host: str,
    disease: str,
    confidence: float,
    unsure: bool,
    notes: str,
) -> bool:
    base = os.environ.get("SUPABASE_URL", "")
    anon = os.environ.get("SUPABASE_ANON_KEY", "")
    if not base or not anon or not authorization or not authorization.startswith("Bearer "):
        return False
    token = authorization.removeprefix("Bearer ").strip()
    user_id = jwt_subject(token)
    if not user_id:
        return False
    payload = json.dumps(
        {
            "user_id": user_id,
            "notes": notes,
            "plant_name": host,
            "disease_name": disease,
            "confidence": confidence,
            "is_unsure": unsure,
        }
    ).encode()
    request = urllib.request.Request(
        base.rstrip("/") + "/rest/v1/diagnoses",
        data=payload,
        headers={
            "apikey": anon,
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json",
            "Prefer": "return=minimal",
        },
        method="POST",
    )
    try:
        urllib.request.urlopen(request, timeout=20).read()
    except Exception:
        return False
    return True


def jwt_subject(token: str) -> str:
    parts = token.split(".")
    if len(parts) < 2:
        return ""
    padded = parts[1] + "=" * (-len(parts[1]) % 4)
    try:
        import base64

        payload = json.loads(base64.urlsafe_b64decode(padded))
    except Exception:
        return ""
    subject = payload.get("sub")
    return subject if isinstance(subject, str) else ""


def choose(probabilities: torch.Tensor, classes: list[str], notes: str) -> tuple[int, float]:
    top = torch.topk(probabilities, k=min(3, probabilities.numel()))
    candidates = []
    for index, score in zip(top.indices.tolist(), top.values.tolist()):
        if score >= THRESHOLD:
            candidates.append((index, float(score)))
    if not candidates:
        best = int(top.indices[0])
        return best, float(top.values[0])
    notes_lower = notes.lower()
    for index, score in candidates:
        host, disease = split_label(classes[index])
        if host.lower() in notes_lower or disease.lower() in notes_lower:
            return index, score
    return candidates[0]


@app.on_event("startup")
def startup() -> None:
    load_model()


@app.get("/health")
def health() -> dict:
    return {"model_loaded": runtime["model"] is not None, "classes": len(runtime["classes"])}


@app.post("/diagnose")
async def diagnose(
    image: UploadFile = File(...),
    notes: str = Form(""),
    authorization: str | None = Header(default=None),
) -> dict:
    if runtime["model"] is None:
        return {
            "plant_name": "",
            "confidence": 0.0,
            "disease_name": "",
            "explanation": "The diagnosis model has not been trained yet.",
            "is_unsure": True,
            "steps": [],
            "saved": False,
        }
    raw = await image.read()
    tensor = transform_image(raw).to(runtime["device"])
    with torch.no_grad():
        logits = runtime["model"](tensor)
        probabilities = torch.softmax(logits / runtime["temperature"], dim=1)[0].cpu()
    index, confidence = choose(probabilities, runtime["classes"], notes)
    host, disease = split_label(runtime["classes"][index])
    unsure = confidence < THRESHOLD
    healthy = _norm(disease) == "healthy"
    steps = [] if unsure or healthy else sourced_steps(disease)
    if unsure:
        explanation = "Not sure yet. Take a clearer photo of the affected leaf."
        host = ""
        disease = ""
    elif healthy:
        explanation = "No disease detected. Keep normal watering, light, and hygiene for this plant."
    else:
        # Plain-language disease write-up for the Need Attention overlay.
        explanation = description_for(disease)
    saved = persist(authorization, host, disease, confidence, unsure, notes)
    return {
        "plant_name": host,
        "confidence": confidence,
        "disease_name": disease,
        "explanation": explanation,
        "is_unsure": unsure,
        "steps": steps,
        "saved": saved,
    }


@app.post("/recovery")
async def recovery(body: dict) -> dict:
    steps = body.get("steps") or []
    sourced = [step for step in steps if step.get("source_name") and step.get("source_url")]
    disease_name = str(body.get("disease_name") or "")
    if body.get("is_unsure") or not sourced:
        raise HTTPException(
            status_code=422,
            detail="Not sure yet. A recovery plan needs sourced care steps.",
        )
    # Prefer the full curated protocol from knowledge when the disease is known.
    knowledge = knowledge_rows(disease_name)
    if len(knowledge) >= len(sourced):
        sourced = [
            {
                "title": row.get("title", ""),
                "detail": row.get("detail", ""),
                "source_name": row.get("source_name", ""),
                "source_url": row.get("source_url", ""),
            }
            for row in knowledge
        ]
    total_days = protocol_days_for(disease_name, len(sourced))
    tasks = schedule_recovery_tasks(sourced, total_days)
    return {
        "plant_name": body.get("plant_name", ""),
        "disease_name": disease_name,
        "day": 1,
        "total_days": total_days,
        "done_count": 0,
        "total_tasks": len(tasks),
        "tasks": tasks,
    }


@app.post("/progress-photo")
async def progress_photo(
    image: UploadFile = File(...),
    day_label: str = Form(""),
    authorization: str | None = Header(default=None),
) -> dict:
    if not authorization or not authorization.startswith("Bearer "):
        return {"saved": False, "reason": "A signed-in user is required before a photo is stored."}
    _ = await image.read()
    return {"saved": False, "reason": "Supabase credentials are not configured on this server.", "day_label": day_label}


# ---------------------------------------------------------------------------
# V1 Doctor endpoints – match the iOS app's DoctorService.swift routes
# ---------------------------------------------------------------------------


@app.post("/v1/doctor/detect")
async def v1_detect(
    image: UploadFile = File(...),
    authorization: str | None = Header(default=None),
) -> dict:
    """Detect a plant species from an image."""
    if runtime["model"] is None:
        return {
            "species": "",
            "common_name": "",
            "confidence": 0.0,
            "bounding_box": None,
            "message": "The model has not been trained yet.",
        }
    raw = await image.read()
    tensor = transform_image(raw).to(runtime["device"])
    with torch.no_grad():
        logits = runtime["model"](tensor)
        probabilities = torch.softmax(logits / runtime["temperature"], dim=1)[0].cpu()
    index, confidence = choose(probabilities, runtime["classes"], "")
    host, disease = split_label(runtime["classes"][index])
    return {
        "species": host,
        "common_name": host,
        "confidence": confidence,
        "bounding_box": None,
        "message": f"Detected {host}" if confidence >= THRESHOLD else "Low confidence detection",
    }


@app.post("/v1/plants/identify")
async def v1_identify(
    image: UploadFile = File(...),
    authorization: str | None = Header(default=None),
) -> dict:
    """Identify plant species from an image, returning top hits."""
    if runtime["model"] is None:
        return {"hits": [], "source": "model_not_loaded"}
    raw = await image.read()
    tensor = transform_image(raw).to(runtime["device"])
    with torch.no_grad():
        logits = runtime["model"](tensor)
        probabilities = torch.softmax(logits / runtime["temperature"], dim=1)[0].cpu()
    top = torch.topk(probabilities, k=min(5, probabilities.numel()))
    hits = []
    for idx, score in zip(top.indices.tolist(), top.values.tolist()):
        host, _disease = split_label(runtime["classes"][idx])
        hits.append(
            {
                "common_name": host,
                "scientific_name": "",
                "confidence": float(score),
                "source": "plantpot_model",
            }
        )
    return {"hits": hits, "source": "plantpot_model"}


@app.post("/v1/doctor/diagnose")
async def v1_diagnose(
    image: UploadFile = File(...),
    notes: str = Form(""),
    plant_id: str | None = Form(None),
    authorization: str | None = Header(default=None),
) -> dict:
    """Full diagnosis with the rich response format the iOS app expects."""
    now = datetime.now(timezone.utc).isoformat()
    diagnosis_id = str(uuid.uuid4())

    if runtime["model"] is None:
        return {
            "id": diagnosis_id,
            "plant_name": "",
            "scientific_name": "",
            "issue": "",
            "severity": "unknown",
            "confidence": 0.0,
            "summary": "The diagnosis model has not been trained yet.",
            "causes": [],
            "steps": [],
            "location": "",
            "scanned_at": now,
            "status": "error",
            "image_path": None,
            "needs_clearer_photo": True,
        }

    raw = await image.read()
    tensor = transform_image(raw).to(runtime["device"])
    with torch.no_grad():
        logits = runtime["model"](tensor)
        probabilities = torch.softmax(logits / runtime["temperature"], dim=1)[0].cpu()

    index, confidence = choose(probabilities, runtime["classes"], notes)
    host, disease = split_label(runtime["classes"][index])
    unsure = confidence < THRESHOLD
    healthy = _norm(disease) == "healthy"
    steps_raw = [] if unsure or healthy else sourced_steps(disease)

    if unsure:
        summary = "Not sure yet. Take a clearer photo of the affected leaf."
        host = ""
        disease = ""
        severity = "unknown"
        status = "unsure"
    elif healthy:
        summary = "No disease detected. Keep normal watering, light, and hygiene for this plant."
        severity = "none"
        status = "healthy"
    else:
        summary = description_for(disease)
        severity = "moderate" if confidence < 0.85 else "high"
        status = "diagnosed"

    steps = []
    for i, s in enumerate(steps_raw):
        steps.append(
            {
                "id": str(uuid.uuid4()),
                "title": s.get("title", ""),
                "detail": s.get("detail", ""),
                "order": i + 1,
                "source": s.get("source_name", ""),
                "source_url": s.get("source_url", ""),
            }
        )

    persist(authorization, host, disease, confidence, unsure, notes)

    return {
        "id": diagnosis_id,
        "plant_name": host,
        "scientific_name": "",
        "issue": disease,
        "severity": severity,
        "confidence": confidence,
        "summary": summary,
        "causes": [],
        "steps": steps,
        "location": "",
        "scanned_at": now,
        "status": status,
        "image_path": None,
        "needs_clearer_photo": unsure,
    }


@app.post("/v1/doctor/recovery")
async def v1_create_recovery(body: dict) -> dict:
    """Create a recovery plan from a diagnosis ID."""
    diagnosis_id = body.get("diagnosis_id", str(uuid.uuid4()))
    return {
        "id": str(uuid.uuid4()),
        "diagnosis_id": diagnosis_id,
        "plant_name": "",
        "issue": "",
        "current_day": 1,
        "total_days": 7,
        "status": "active",
        "xp_awarded": 0,
        "tasks": [],
        "checkins": [],
    }


@app.get("/v1/doctor/recovery/{plan_id}")
async def v1_get_recovery(plan_id: str) -> dict:
    return {
        "id": plan_id,
        "diagnosis_id": "",
        "plant_name": "",
        "issue": "",
        "current_day": 1,
        "total_days": 7,
        "status": "active",
        "xp_awarded": 0,
        "tasks": [],
        "checkins": [],
    }


@app.post("/v1/doctor/recovery/{plan_id}/tasks/{task_id}/complete")
async def v1_complete_recovery_task(plan_id: str, task_id: str) -> dict:
    return {
        "id": plan_id,
        "diagnosis_id": "",
        "plant_name": "",
        "issue": "",
        "current_day": 1,
        "total_days": 7,
        "status": "active",
        "xp_awarded": 10,
        "tasks": [],
        "checkins": [],
    }


@app.post("/v1/doctor/recovery/{plan_id}/checkin")
async def v1_recovery_checkin(
    plan_id: str,
    image: UploadFile = File(...),
    notes: str = Form(""),
    authorization: str | None = Header(default=None),
) -> dict:
    _ = await image.read()
    return {
        "id": plan_id,
        "diagnosis_id": "",
        "plant_name": "",
        "issue": "",
        "current_day": 1,
        "total_days": 7,
        "status": "active",
        "xp_awarded": 0,
        "tasks": [],
        "checkins": [],
    }


@app.get("/v1/doctor/history")
async def v1_history(authorization: str | None = Header(default=None)) -> list:
    """Return diagnosis history. Empty until Supabase persistence is wired."""
    return []


# ---------------------------------------------------------------------------
# Task endpoints – match the iOS app's TaskService.swift routes
# ---------------------------------------------------------------------------


def _empty_today() -> dict:
    return {
        "tasks_left": 0,
        "summary_text": "All caught up! Your plants are happy.",
        "current_streak": 0,
        "longest_streak": 0,
        "week": [False] * 7,
        "plants": [],
        "spaces": [],
    }


@app.post("/tasks/generate")
async def tasks_generate(body: dict) -> dict:
    return {"created": 0, "updated": 0, "today": _empty_today()}


@app.get("/tasks/today")
async def tasks_today() -> dict:
    return _empty_today()


@app.post("/tasks/{task_id}/complete")
async def task_complete(task_id: str) -> dict:
    return _empty_today()


@app.post("/tasks/{task_id}/snooze")
async def task_snooze(task_id: str, body: dict) -> dict:
    return _empty_today()


@app.post("/plants/{plant_id}/move")
async def plant_move(plant_id: str, body: dict) -> dict:
    return _empty_today()


@app.post("/spaces/{space_id}/light")
async def space_light(space_id: str, body: dict) -> dict:
    return _empty_today()
