"""Score the lab-trained disease model on field photos.

PlantDoc and PlantSeg are never added to the training folders.
A folder is scored only when its name maps to a PlantVillage class.
Unmapped folders are counted and left out of the accuracy.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

import torch
from PIL import Image
from torchvision import transforms

from train_disease import THRESHOLD, build_model, device_name, score

ROOT = Path(__file__).resolve().parents[1]
MODELS = ROOT / "data" / "models"
READY = ROOT / "data" / "ready"

PLANTDOC_TO_VILLAGE = {
    "Apple Scab Leaf": "Apple___Apple_scab",
    "Apple leaf": "Apple___healthy",
    "Apple rust leaf": "Apple___Cedar_apple_rust",
    "Bell_pepper leaf spot": "Pepper,_bell___Bacterial_spot",
    "Bell_pepper leaf": "Pepper,_bell___healthy",
    "Blueberry leaf": "Blueberry___healthy",
    "Cherry leaf": "Cherry_(including_sour)___healthy",
    "Corn Gray leaf spot": "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot",
    "Corn leaf blight": "Corn_(maize)___Northern_Leaf_Blight",
    "Corn rust leaf": "Corn_(maize)___Common_rust_",
    "Peach leaf": "Peach___healthy",
    "Potato leaf early blight": "Potato___Early_blight",
    "Potato leaf late blight": "Potato___Late_blight",
    "Raspberry leaf": "Raspberry___healthy",
    "Soyabean leaf": "Soybean___healthy",
    "Squash Powdery mildew leaf": "Squash___Powdery_mildew",
    "Strawberry leaf": "Strawberry___healthy",
    "Tomato Early blight leaf": "Tomato___Early_blight",
    "Tomato Septoria leaf spot": "Tomato___Septoria_leaf_spot",
    "Tomato leaf bacterial spot": "Tomato___Bacterial_spot",
    "Tomato leaf late blight": "Tomato___Late_blight",
    "Tomato leaf mosaic virus": "Tomato___Tomato_mosaic_virus",
    "Tomato leaf yellow virus": "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato leaf": "Tomato___healthy",
    "Tomato mold leaf": "Tomato___Leaf_Mold",
    "Tomato two spotted spider mites leaf": "Tomato___Spider_mites Two-spotted_spider_mite",
    "grape leaf black rot": "Grape___Black_rot",
    "grape leaf": "Grape___healthy",
}


def eval_transform():
    return transforms.Compose(
        [
            transforms.Resize(256),
            transforms.CenterCrop(224),
            transforms.ToTensor(),
            transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225]),
        ]
    )


def load_model(device: str):
    saved = torch.load(MODELS / "disease.pt", map_location="cpu")
    names = saved["classes"]
    model = build_model(len(names))
    model.load_state_dict(saved["state_dict"])
    model.to(device).eval()
    temperature = 1.0
    temp_path = MODELS / "disease_temperature.json"
    if temp_path.exists():
        temperature = float(json.loads(temp_path.read_text())["temperature"])
    return model, names, temperature


PLANTWILD_TO_VILLAGE = {
    "apple black rot": "Apple___Black_rot",
    "apple leaf": "Apple___healthy",
    "apple rust": "Apple___Cedar_apple_rust",
    "apple scab": "Apple___Apple_scab",
    "bell pepper leaf": "Pepper,_bell___healthy",
    "bell pepper leaf spot": "Pepper,_bell___Bacterial_spot",
    "blueberry leaf": "Blueberry___healthy",
    "cherry leaf": "Cherry_(including_sour)___healthy",
    "cherry powdery mildew": "Cherry_(including_sour)___Powdery_mildew",
    "citrus greening disease": "Orange___Haunglongbing_(Citrus_greening)",
    "corn gray leaf spot": "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot",
    "corn leaf": "Corn_(maize)___healthy",
    "corn northern leaf blight": "Corn_(maize)___Northern_Leaf_Blight",
    "corn rust": "Corn_(maize)___Common_rust_",
    "grape black rot": "Grape___Black_rot",
    "grape leaf": "Grape___healthy",
    "peach leaf": "Peach___healthy",
    "potato early blight": "Potato___Early_blight",
    "potato late blight": "Potato___Late_blight",
    "potato leaf": "Potato___healthy",
    "raspberry leaf": "Raspberry___healthy",
    "soybean leaf": "Soybean___healthy",
    "squash powdery mildew": "Squash___Powdery_mildew",
    "strawberry leaf": "Strawberry___healthy",
    "strawberry leaf scorch": "Strawberry___Leaf_scorch",
    "tomato bacterial leaf spot": "Tomato___Bacterial_spot",
    "tomato early blight": "Tomato___Early_blight",
    "tomato late blight": "Tomato___Late_blight",
    "tomato leaf": "Tomato___healthy",
    "tomato leaf mold": "Tomato___Leaf_Mold",
    "tomato mosaic virus": "Tomato___Tomato_mosaic_virus",
    "tomato septoria leaf spot": "Tomato___Septoria_leaf_spot",
    "tomato yellow leaf curl virus": "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
}

PLANTSEG_PREFIXES = {
    "apple_black_rot": "Apple___Black_rot",
    "apple_scab": "Apple___Apple_scab",
    "apple_rust": "Apple___Cedar_apple_rust",
    "cherry_powdery_mildew": "Cherry_(including_sour)___Powdery_mildew",
    "corn_gray_leaf_spot": "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot",
    "corn_rust": "Corn_(maize)___Common_rust_",
    "grape_black_rot": "Grape___Black_rot",
    "potato_early_blight": "Potato___Early_blight",
    "potato_late_blight": "Potato___Late_blight",
    "squash_powdery_mildew": "Squash___Powdery_mildew",
    "strawberry_leaf_scorch": "Strawberry___Leaf_scorch",
    "tomato_bacterial": "Tomato___Bacterial_spot",
    "tomato_early_blight": "Tomato___Early_blight",
    "tomato_late_blight": "Tomato___Late_blight",
    "tomato_leaf_mold": "Tomato___Leaf_Mold",
    "tomato_mosaic": "Tomato___Tomato_mosaic_virus",
    "tomato_septoria": "Tomato___Septoria_leaf_spot",
    "tomato_yellow_leaf_curl": "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
}


def image_files(folder: Path) -> list[Path]:
    return [path for path in folder.iterdir() if path.suffix.lower() in {".jpg", ".jpeg", ".png"}]


def score_pairs(model, device, names: list[str], pairs: list[tuple[Path, int]], temperature: float) -> dict | None:
    if not pairs:
        return None
    pipeline = eval_transform()
    logits_all = []
    labels_all = []
    batch_paths: list[torch.Tensor] = []
    batch_labels: list[int] = []

    def flush() -> None:
        if not batch_paths:
            return
        batch = torch.stack(batch_paths).to(device)
        with torch.no_grad():
            logits_all.append(model(batch).cpu())
        labels_all.extend(batch_labels)
        batch_paths.clear()
        batch_labels.clear()

    for path, class_index in pairs:
        try:
            image = Image.open(path).convert("RGB")
        except OSError:
            continue
        batch_paths.append(pipeline(image))
        batch_labels.append(class_index)
        if len(batch_paths) == 32:
            flush()
    flush()
    if not labels_all:
        return None
    logits = torch.cat(logits_all)
    labels = torch.tensor(labels_all)
    return score(logits, labels, names, temperature)


def score_plantdoc(model, device, names, temperature) -> dict | None:
    root = READY / "plantdoc" / "PlantDoc-Dataset-master"
    if not root.exists():
        print("PlantDoc is not unpacked")
        return None
    index_of = {name: index for index, name in enumerate(names)}
    pairs = []
    skipped = {}
    for folder in root.rglob("*"):
        if not folder.is_dir() or folder.parent.name not in {"train", "test"}:
            continue
        target = PLANTDOC_TO_VILLAGE.get(folder.name)
        class_index = index_of.get(target) if target else None
        files = image_files(folder)
        if class_index is None:
            if files:
                skipped[folder.name] = len(files)
            continue
        pairs.extend((path, class_index) for path in files)
    metrics = score_pairs(model, device, names, pairs, temperature)
    if metrics is None:
        print("PlantDoc had no mapped images")
        return None
    metrics["source"] = "PlantDoc"
    metrics["licence"] = "CC BY 4.0"
    metrics["mapped_images"] = metrics["images"]
    metrics["unmapped_folders"] = skipped
    metrics["note"] = "Field photos. This set was not used for training."
    return metrics


def score_plantwild(model, device, names, temperature) -> dict | None:
    root = READY / "plantwild" / "plantwild" / "images"
    if not root.exists():
        print("PlantWild is not unpacked")
        return None
    index_of = {name: index for index, name in enumerate(names)}
    pairs = []
    skipped = {}
    for folder in sorted(path for path in root.iterdir() if path.is_dir()):
        target = PLANTWILD_TO_VILLAGE.get(folder.name)
        class_index = index_of.get(target) if target else None
        files = image_files(folder)
        if class_index is None:
            skipped[folder.name] = len(files)
            continue
        pairs.extend((path, class_index) for path in files)
    metrics = score_pairs(model, device, names, pairs, temperature)
    if metrics is None:
        return None
    metrics["source"] = "PlantWild"
    metrics["licence"] = "CC BY-NC-ND 4.0"
    metrics["mapped_images"] = metrics["images"]
    metrics["unmapped_image_count"] = sum(skipped.values())
    metrics["note"] = "Field test only. Images were not used for training and are not redistributed."
    return metrics


def score_plantseg_test(model, device, names, temperature) -> dict | None:
    root = READY / "plantseg" / "Plantseg" / "images" / "test"
    if not root.exists():
        print("PlantSeg test images are not unpacked")
        return None
    index_of = {name: index for index, name in enumerate(names)}
    pairs = []
    skipped = 0
    prefixes = sorted(PLANTSEG_PREFIXES, key=len, reverse=True)
    for path in image_files(root):
        stem = path.stem.lower()
        target = None
        for prefix in prefixes:
            if stem.startswith(prefix):
                target = PLANTSEG_PREFIXES[prefix]
                break
        class_index = index_of.get(target) if target else None
        if class_index is None:
            skipped += 1
            continue
        pairs.append((path, class_index))
    metrics = score_pairs(model, device, names, pairs, temperature)
    if metrics is None:
        return None
    metrics["source"] = "PlantSeg v6 test split"
    metrics["mapped_images"] = metrics["images"]
    metrics["unmapped_images"] = skipped
    metrics["note"] = "Official test images only. This split was not used for training."
    return metrics


def append_card(rows: list[dict]) -> None:
    card = MODELS / "DISEASE_MODEL_CARD.md"
    if not card.exists():
        return
    text = card.read_text()
    marker = "\n## Field photos\n"
    if marker in text:
        text = text.split(marker)[0].rstrip() + "\n"
    lines = [text.rstrip(), "", "## Field photos", ""]
    lines.append("These numbers were measured after training. None of these images were in the training folders.")
    for row in rows:
        lines.append("")
        lines.append(f"### {row['source']}")
        lines.append("")
        lines.append(f"Mapped images: {row['images']}")
        lines.append(f"Top-1 accuracy: {row['top1_accuracy']}")
        lines.append(f"Top-3 accuracy: {row['top3_accuracy']}")
        lines.append(f"Share at or above {THRESHOLD:.2f}: {row['accepted_rate']}")
        lines.append(f"Top-1 accuracy on that share: {row['accepted_top1_accuracy']}")
        if row.get("note"):
            lines.append(row["note"])
    card.write_text("\n".join(lines) + "\n")


def main() -> None:
    if not (MODELS / "disease.pt").exists():
        print("disease.pt is missing, so field photos were not scored.", file=sys.stderr)
        sys.exit(1)
    device = device_name()
    model, names, temperature = load_model(device)
    jobs = [
        ("field_plantdoc_metrics.json", score_plantdoc),
        ("field_plantwild_metrics.json", score_plantwild),
        ("field_plantseg_metrics.json", score_plantseg_test),
    ]
    written = []
    MODELS.mkdir(parents=True, exist_ok=True)
    for filename, scorer in jobs:
        metrics = scorer(model, device, names, temperature)
        if metrics is None:
            print(f"skipped {filename}")
            continue
        (MODELS / filename).write_text(json.dumps(metrics, indent=2))
        summary = {key: metrics[key] for key in metrics if key not in {"per_class", "unmapped_folders"}}
        print(json.dumps(summary, indent=2))
        written.append(metrics)
    if written:
        append_card(written)


if __name__ == "__main__":
    main()
