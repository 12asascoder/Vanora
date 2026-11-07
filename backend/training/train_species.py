"""Fine-tune species identification on PlantNet-300K.

Prefer v2.0 (Zenodo 10419064) when prepared; fall back to v1.1 / v1.0.
Writes data/models/species.pt for Core ML export into PlantDetector.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import torch
import torch.nn as nn
from torch.utils.data import DataLoader
from torchvision import datasets, transforms

from train_disease import build_model, collect_logits, device_name, fit_temperature, run_epoch, score

ROOT = Path(__file__).resolve().parents[1]
READY_ROOT = ROOT / "data" / "ready" / "plantnet300k"
OUT = ROOT / "data" / "models"

# Preferred order: newest / best labels first.
VERSION_CANDIDATES = [
    ("v2.0", READY_ROOT / "v2.0_named"),
    ("v1.1", READY_ROOT / "v1.1"),
    ("v1.1-legacy", READY_ROOT),
    ("v1.0", READY_ROOT / "v1.0"),
]


def refuse(message: str) -> None:
    print(message, file=sys.stderr)
    sys.exit(1)


def split_dir(root: Path, name: str) -> Path | None:
    for candidate in (name, f"images_{name}"):
        direct = root / candidate
        if direct.is_dir() and any(direct.iterdir()):
            return direct
        matches = [path for path in root.rglob(candidate) if path.is_dir()]
        matches.sort(key=lambda path: len(path.parts))
        for path in matches:
            if any(child.is_dir() for child in path.iterdir()):
                return path
    return None


def resolve_version(requested: str | None) -> tuple[str, Path, Path, Path]:
    candidates = VERSION_CANDIDATES
    if requested:
        requested = requested.lower().lstrip("v")
        aliases = {
            "2": "v2.0",
            "2.0": "v2.0",
            "1.1": "v1.1",
            "1.0": "v1.0",
            "1": "v1.1",
        }
        key = aliases.get(requested, requested if requested.startswith("v") else f"v{requested}")
        candidates = [item for item in VERSION_CANDIDATES if item[0].startswith(key.split("-")[0])]
        if not candidates:
            refuse(f"Unknown PlantNet version '{requested}'. Use v2.0, v1.1, or v1.0.")

    for label, root in candidates:
        if not root.exists():
            continue
        train_root = split_dir(root, "train")
        val_root = split_dir(root, "val")
        test_root = split_dir(root, "test")
        if train_root and val_root and test_root:
            return label, train_root, val_root, test_root
    refuse(
        "No prepared PlantNet split found. Download with "
        "`python training/download.py plantnet-all`, then `python training/prepare.py`."
    )


def make_loader(folder: Path, train: bool, batch_size: int) -> DataLoader:
    if train:
        transform = transforms.Compose(
            [
                transforms.RandomResizedCrop(224, scale=(0.6, 1.0)),
                transforms.RandomHorizontalFlip(),
                transforms.RandomRotation(20),
                transforms.ColorJitter(0.3, 0.3, 0.3, 0.05),
                transforms.ToTensor(),
                transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225]),
            ]
        )
    else:
        transform = transforms.Compose(
            [
                transforms.Resize(256),
                transforms.CenterCrop(224),
                transforms.ToTensor(),
                transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225]),
            ]
        )
    dataset = datasets.ImageFolder(folder, transform=transform)
    return DataLoader(dataset, batch_size=batch_size, shuffle=train, num_workers=0)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--version", default=None, help="v2.0 (default if ready), v1.1, or v1.0")
    parser.add_argument("--epochs", type=int, default=3)
    parser.add_argument("--batch-size", type=int, default=64)
    args = parser.parse_args()

    label, train_root, val_root, test_root = resolve_version(args.version)
    print(f"training species model on PlantNet-300K {label}")
    print(f"train={train_root}\nval={val_root}\ntest={test_root}")

    device = device_name()
    train_loader = make_loader(train_root, True, args.batch_size)
    val_loader = make_loader(val_root, False, args.batch_size)
    test_loader = make_loader(test_root, False, args.batch_size)
    names = train_loader.dataset.classes
    print(f"classes={len(names)} device={device}")

    model = build_model(len(names)).to(device)
    optimizer = torch.optim.Adam(model.parameters(), lr=1e-3)
    loss_fn = nn.CrossEntropyLoss()
    for epoch in range(args.epochs):
        train_loss = run_epoch(model, train_loader, optimizer, loss_fn, device, True)
        val_loss = run_epoch(model, val_loader, optimizer, loss_fn, device, False)
        print(f"epoch {epoch + 1} train {train_loss:.4f} val {val_loss:.4f}")

    val_logits, val_labels = collect_logits(model, val_loader, device)
    temperature = fit_temperature(val_logits, val_labels)
    test_logits, test_labels = collect_logits(model, test_loader, device)
    metrics = score(test_logits, test_labels, names, temperature)
    metrics["version"] = label
    metrics["epochs"] = args.epochs

    OUT.mkdir(parents=True, exist_ok=True)
    torch.save(
        {"state_dict": model.cpu().state_dict(), "classes": names, "version": label},
        OUT / "species.pt",
    )
    (OUT / "species_temperature.json").write_text(json.dumps({"temperature": temperature}))
    (OUT / "species_metrics.json").write_text(
        json.dumps({key: metrics[key] for key in metrics if key != "per_class"}, indent=2)
    )
    card = [
        "# Species model card",
        "",
        f"Backbone: torchvision MobileNetV3 Small, fine-tuned on PlantNet-300K {label}.",
        "Concept DOI: https://doi.org/10.5281/zenodo.4726652",
        f"Holdout images: {metrics['images']}",
        f"Top-1 accuracy: {metrics['top1_accuracy']}",
        f"Top-3 accuracy: {metrics['top3_accuracy']}",
        f"Temperature: {metrics['temperature']}",
        "A confidence under 0.60 is unknown.",
        "Export with: python training/export_coreml.py",
    ]
    (OUT / "SPECIES_MODEL_CARD.md").write_text("\n".join(card) + "\n")
    print(json.dumps({key: metrics[key] for key in metrics if key != "per_class"}, indent=2))


if __name__ == "__main__":
    main()
