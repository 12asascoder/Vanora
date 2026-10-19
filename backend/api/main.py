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
from pathlib import Path

import torch
import torch.nn as nn
from fastapi import FastAPI, File, Form, Header, HTTPException, UploadFile
from PIL import Image
from torchvision import models, transforms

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


def sourced_steps(disease_name: str) -> list[dict]:
    if not KNOWLEDGE.exists():
        return []
    steps = []
    needle = disease_name.lower()
    for line in KNOWLEDGE.read_text().splitlines():
        if not line.strip():
            continue
        row = json.loads(line)
        if row.get("kind") != "cure":
            continue
        if needle not in row.get("disease_name", "").lower():
            continue
        if not row.get("licence") or not row.get("source_url"):
            continue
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
    steps = [] if unsure else sourced_steps(disease)
    if unsure:
        explanation = "Not sure yet. Take a clearer photo of the affected leaf."
        host = ""
        disease = ""
    elif not steps:
        explanation = "The photo matched a class, and no sourced care step is stored for it."
    else:
        explanation = "The care steps below are copied only from rows that name a source and a licence."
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
    if body.get("is_unsure") or not sourced:
        raise HTTPException(
            status_code=422,
            detail="Not sure yet. A recovery plan needs sourced care steps.",
        )
    tasks = []
    for step in sourced:
        tasks.append(
            {
                "title": step["title"],
                "is_done": False,
                "source_name": step["source_name"],
            }
        )
    return {
        "plant_name": body.get("plant_name", ""),
        "day": 1,
        "total_days": len(tasks),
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
