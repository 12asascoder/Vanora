"""PlantVillage MobileNetV3 disease inference with a colour-heuristic fallback."""

from __future__ import annotations

import json
from dataclasses import dataclass
from io import BytesIO
from pathlib import Path

import numpy as np
from PIL import Image

from app.ml.disease_profiles import description_for

ROOT = Path(__file__).resolve().parents[2]
MODELS = ROOT / "data" / "models"
THRESHOLD = 0.60
HEURISTIC_THRESHOLD = 0.40

SPECIES_LABELS = [
    "monstera_deliciosa",
    "epipremnum_aureum",
    "sansevieria_trifasciata",
    "spathiphyllum",
    "aloe_vera",
    "ficus_lyrata",
    "cactus",
    "not_plant",
]

CROP_HOSTS = {
    "grape",
    "apple",
    "corn",
    "maize",
    "tomato",
    "potato",
    "peach",
    "pepper_bell",
    "strawberry",
    "blueberry",
    "cherry_including_sour",
    "orange",
    "raspberry",
    "soybean",
    "squash",
}

_runtime: dict = {
    "model": None,
    "classes": [],
    "temperature": 1.0,
    "device": "cpu",
    "tried": False,
}


@dataclass(frozen=True)
class InferenceResult:
    host: str
    disease: str
    confidence: float
    is_unsure: bool
    is_healthy: bool
    explanation: str
    source: str


def split_label(label: str) -> tuple[str, str]:
    parts = label.split("___")
    host = parts[0].replace("_", " ")
    disease = parts[1].replace("_", " ") if len(parts) > 1 else label
    return host, disease


def _norm(text: str) -> str:
    return " ".join(
        text.lower().replace("_", " ").replace("(", " ").replace(")", " ").split()
    )


def _device_name(torch_mod) -> str:
    if torch_mod.backends.mps.is_available():
        return "mps"
    if torch_mod.cuda.is_available():
        return "cuda"
    return "cpu"


def load_disease_model() -> None:
    if _runtime["model"] is not None:
        return
    weights = MODELS / "disease.pt"
    if not weights.exists():
        raise FileNotFoundError(f"disease weights missing: {weights}")
    try:
        import torch
        import torch.nn as nn
        from torchvision import models
    except ImportError as exc:
        raise RuntimeError(
            "torch is required to load disease.pt. Install backend/requirements-ml.txt."
        ) from exc

    saved = torch.load(weights, map_location="cpu", weights_only=False)
    classes = saved["classes"]
    model = models.mobilenet_v3_small(weights=None)
    model.classifier[3] = nn.Linear(model.classifier[3].in_features, len(classes))
    model.load_state_dict(saved["state_dict"])
    device = _device_name(torch)
    model.to(device).eval()
    temperature = 1.0
    temp_path = MODELS / "disease_temperature.json"
    if temp_path.exists():
        temperature = float(json.loads(temp_path.read_text())["temperature"])
    _runtime.update(
        model=model,
        classes=classes,
        temperature=temperature,
        device=device,
        tried=True,
    )


def model_status() -> dict:
    load_disease_model()
    return {
        "loaded": _runtime["model"] is not None,
        "classes": len(_runtime["classes"]),
        "device": _runtime["device"],
    }


def _vector(image_bytes: bytes) -> np.ndarray:
    image = Image.open(BytesIO(image_bytes)).convert("RGB").resize((64, 64))
    return np.asarray(image, dtype=np.float32) / 255.0


def _heuristic_detect(image_bytes: bytes) -> tuple[str, float, tuple[float, float, float, float]]:
    arr = _vector(image_bytes)
    green = arr[:, :, 1].mean()
    red = arr[:, :, 0].mean()
    blue = arr[:, :, 2].mean()
    plant_score = float(np.clip((green - max(red, blue) + 0.25) * 1.6, 0, 1))
    box = (0.15, 0.12, 0.7, 0.76)
    if plant_score < 0.35:
        return "not_plant", 1 - plant_score, (0.1, 0.1, 0.8, 0.8)
    idx = int((green * 10 + red * 4) % (len(SPECIES_LABELS) - 1))
    return SPECIES_LABELS[idx], max(plant_score, 0.55), box


def _heuristic_diagnose(image_bytes: bytes, notes: str) -> tuple[str, float]:
    arr = _vector(image_bytes)
    yellow = float(np.clip(arr[:, :, 0].mean() - arr[:, :, 2].mean(), 0, 1))
    text = notes.lower()
    if "mildew" in text or "white" in text:
        return "powdery_mildew", 0.82
    if "soggy" in text or "overwater" in text or "limp" in text:
        return "overwatering", 0.8
    if yellow > 0.12 or "yellow" in text:
        return "leaf_chlorosis", min(0.55 + yellow, 0.91)
    if arr.mean() > 0.55:
        return "healthy", 0.7
    return "leaf_chlorosis", 0.48


def _transform_image(raw: bytes):
    from torchvision import transforms

    image = Image.open(BytesIO(raw)).convert("RGB")
    pipeline = transforms.Compose(
        [
            transforms.Resize(256),
            transforms.CenterCrop(224),
            transforms.ToTensor(),
            transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225]),
        ]
    )
    return pipeline(image).unsqueeze(0)


def _choose(probabilities, classes: list[str], notes: str) -> tuple[int, float]:
    top = probabilities.topk(k=min(3, probabilities.numel()))
    candidates = []
    for index, score in zip(top.indices.tolist(), top.values.tolist(), strict=False):
        if score >= THRESHOLD:
            candidates.append((index, float(score)))
    if not candidates:
        return int(top.indices[0]), float(top.values[0])
    notes_lower = notes.lower()
    for index, score in candidates:
        host, disease = split_label(classes[index])
        if host.lower() in notes_lower or disease.lower() in notes_lower:
            return index, score
    return candidates[0]


def _classify_model(image_bytes: bytes, notes: str) -> InferenceResult:
    import torch

    tensor = _transform_image(image_bytes).to(_runtime["device"])
    with torch.no_grad():
        logits = _runtime["model"](tensor)
        probabilities = torch.softmax(logits / _runtime["temperature"], dim=1)[0].cpu()
    index, confidence = _choose(probabilities, _runtime["classes"], notes)
    host, disease = split_label(_runtime["classes"][index])
    unsure = confidence < THRESHOLD
    healthy = _norm(disease) == "healthy"
    if unsure:
        return InferenceResult(
            host="",
            disease="",
            confidence=confidence,
            is_unsure=True,
            is_healthy=False,
            explanation="Not sure yet. Take a clearer photo of the affected leaf.",
            source="model",
        )
    if healthy:
        return InferenceResult(
            host=host,
            disease="healthy",
            confidence=confidence,
            is_unsure=False,
            is_healthy=True,
            explanation=(
                "No disease detected. Keep normal watering, light, and hygiene for this plant."
            ),
            source="model",
        )
    return InferenceResult(
        host=host,
        disease=disease,
        confidence=confidence,
        is_unsure=False,
        is_healthy=False,
        explanation=description_for(disease),
        source="model",
    )


def _classify_heuristic(image_bytes: bytes, notes: str) -> InferenceResult:
    host, plant_conf, _ = _heuristic_detect(image_bytes)
    disease, confidence = _heuristic_diagnose(image_bytes, notes)
    unsure = confidence < HEURISTIC_THRESHOLD or host == "not_plant"
    healthy = disease == "healthy"
    if unsure:
        explanation = (
            "Confidence is low. Please retake a closer, well-lit photo of the affected leaf."
        )
    elif healthy:
        explanation = (
            "No disease pattern stood out. Keep the current care rhythm and watch new growth."
        )
    else:
        explanation = description_for(disease)
    return InferenceResult(
        host="" if host == "not_plant" else host,
        disease="" if unsure else disease,
        confidence=min(confidence, plant_conf) if host == "not_plant" else confidence,
        is_unsure=unsure,
        is_healthy=healthy and not unsure,
        explanation=explanation,
        source="heuristic",
    )


def classify(image_bytes: bytes, notes: str = "") -> InferenceResult:
    load_disease_model()
    if _runtime["model"] is not None:
        return _classify_model(image_bytes, notes)
    return _classify_heuristic(image_bytes, notes)


def detect_plant(image_bytes: bytes) -> tuple[str, float, tuple[float, float, float, float]]:
    result = classify(image_bytes, "")
    box = (0.15, 0.12, 0.7, 0.76)
    if result.source == "model" and result.host and not result.is_unsure:
        key = result.host.lower().replace(" ", "_")
        if key not in CROP_HOSTS:
            return key, result.confidence, box
    return _heuristic_detect(image_bytes)


def diagnose_disease(image_bytes: bytes, notes: str) -> tuple[str, float]:
    result = classify(image_bytes, notes)
    if result.is_unsure:
        return "leaf_chlorosis", result.confidence
    return result.disease or "healthy", result.confidence
