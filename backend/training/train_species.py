"""Fine-tune species identification on PlantNet-300K version 1.1.

The archive must be the 31,670,505,069 byte file from Zenodo record 5645731.
Metrics are written only after a finished run. This file never fills them in early.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

import torch
import torch.nn as nn
from torch.utils.data import DataLoader
from torchvision import datasets, transforms

from train_disease import build_model, collect_logits, device_name, fit_temperature, run_epoch, score

ROOT = Path(__file__).resolve().parents[1]
ARCHIVE = ROOT / "data" / "raw" / "plantnet_300K.zip"
READY = ROOT / "data" / "ready" / "plantnet300k"
OUT = ROOT / "data" / "models"
EXPECTED_BYTES = 31670505069


def refuse(message: str) -> None:
    print(message, file=sys.stderr)
    sys.exit(1)


def split_dir(name: str) -> Path | None:
    for candidate in (name, f"images_{name}"):
        matches = [path for path in READY.rglob(candidate) if path.is_dir()]
        if matches:
            return matches[0]
    return None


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
    if not ARCHIVE.exists() or ARCHIVE.stat().st_size != EXPECTED_BYTES:
        size = ARCHIVE.stat().st_size if ARCHIVE.exists() else 0
        refuse(f"Need PlantNet-300K v1.1 ({EXPECTED_BYTES} bytes). Found {size}.")
    train_root = split_dir("train")
    val_root = split_dir("val")
    test_root = split_dir("test")
    if train_root is None or val_root is None or test_root is None:
        refuse(f"Unpack {ARCHIVE.name} with prepare.py. Train/val/test folders were not found.")
    device = device_name()
    train_loader = make_loader(train_root, True, 64)
    val_loader = make_loader(val_root, False, 64)
    test_loader = make_loader(test_root, False, 64)
    names = train_loader.dataset.classes
    model = build_model(len(names)).to(device)
    optimizer = torch.optim.Adam(model.parameters(), lr=1e-3)
    loss_fn = nn.CrossEntropyLoss()
    for epoch in range(3):
        train_loss = run_epoch(model, train_loader, optimizer, loss_fn, device, True)
        val_loss = run_epoch(model, val_loader, optimizer, loss_fn, device, False)
        print(f"epoch {epoch + 1} train {train_loss:.4f} val {val_loss:.4f}")
    val_logits, val_labels = collect_logits(model, val_loader, device)
    temperature = fit_temperature(val_logits, val_labels)
    test_logits, test_labels = collect_logits(model, test_loader, device)
    metrics = score(test_logits, test_labels, names, temperature)
    OUT.mkdir(parents=True, exist_ok=True)
    torch.save({"state_dict": model.cpu().state_dict(), "classes": names}, OUT / "species.pt")
    (OUT / "species_metrics.json").write_text(json.dumps({key: metrics[key] for key in metrics if key != "per_class"}, indent=2))
    card = [
        "# Species model card",
        "",
        "Backbone: torchvision MobileNetV3 Small, fine-tuned on PlantNet-300K version 1.1.",
        "Source: https://zenodo.org/records/5645731",
        f"Holdout images: {metrics['images']}",
        f"Top-1 accuracy: {metrics['top1_accuracy']}",
        f"Top-3 accuracy: {metrics['top3_accuracy']}",
        f"Temperature: {metrics['temperature']}",
        "A confidence under 0.60 is unknown. These numbers are only the official PlantNet test split.",
    ]
    (OUT / "SPECIES_MODEL_CARD.md").write_text("\n".join(card) + "\n")
    print(json.dumps({key: metrics[key] for key in metrics if key != "per_class"}, indent=2))


if __name__ == "__main__":
    main()
