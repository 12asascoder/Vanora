"""Fine-tune a pretrained backbone on PlantVillage and score a held-out split.

Field photos are not used for training. Confidence is calibrated with temperature
scaling. Predictions under 0.60 are treated as unknown.
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

import torch
import torch.nn as nn
from sklearn.metrics import precision_recall_fscore_support
from torch.utils.data import DataLoader
from torchvision import datasets, models, transforms

ROOT = Path(__file__).resolve().parents[1]
READY = ROOT / "data" / "ready" / "disease"
OUT = ROOT / "data" / "models"
THRESHOLD = 0.60


def device_name() -> str:
    if torch.backends.mps.is_available():
        return "mps"
    if torch.cuda.is_available():
        return "cuda"
    return "cpu"


def loaders(image_size: int, batch_size: int) -> tuple[DataLoader, DataLoader, DataLoader, list[str]]:
    train_tf = transforms.Compose(
        [
            transforms.RandomResizedCrop(image_size, scale=(0.6, 1.0)),
            transforms.RandomHorizontalFlip(),
            transforms.RandomRotation(30),
            transforms.ColorJitter(0.4, 0.4, 0.4, 0.1),
            transforms.GaussianBlur(kernel_size=3, sigma=(0.1, 1.5)),
            transforms.ToTensor(),
            transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225]),
            transforms.RandomErasing(p=0.25),
        ]
    )
    eval_tf = transforms.Compose(
        [
            transforms.Resize(image_size + 32),
            transforms.CenterCrop(image_size),
            transforms.ToTensor(),
            transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225]),
        ]
    )
    train_set = datasets.ImageFolder(READY / "train", transform=train_tf)
    val_set = datasets.ImageFolder(READY / "val", transform=eval_tf)
    test_set = datasets.ImageFolder(READY / "test", transform=eval_tf)
    train_loader = DataLoader(train_set, batch_size=batch_size, shuffle=True, num_workers=0)
    val_loader = DataLoader(val_set, batch_size=batch_size, shuffle=False, num_workers=0)
    test_loader = DataLoader(test_set, batch_size=batch_size, shuffle=False, num_workers=0)
    return train_loader, val_loader, test_loader, train_set.classes


def build_model(class_count: int) -> nn.Module:
    model = models.mobilenet_v3_small(weights=models.MobileNet_V3_Small_Weights.DEFAULT)
    model.classifier[3] = nn.Linear(model.classifier[3].in_features, class_count)
    return model


def run_epoch(model, loader, optimizer, loss_fn, device, train: bool) -> float:
    model.train(train)
    total = 0.0
    seen = 0
    for images, labels in loader:
        images = images.to(device)
        labels = labels.to(device)
        if train:
            optimizer.zero_grad()
        with torch.set_grad_enabled(train):
            logits = model(images)
            loss = loss_fn(logits, labels)
            if train:
                loss.backward()
                optimizer.step()
        total += float(loss.item()) * labels.size(0)
        seen += labels.size(0)
    return total / max(seen, 1)


def collect_logits(model, loader, device) -> tuple[torch.Tensor, torch.Tensor]:
    model.eval()
    logits_all = []
    labels_all = []
    with torch.no_grad():
        for images, labels in loader:
            logits_all.append(model(images.to(device)).cpu())
            labels_all.append(labels)
    return torch.cat(logits_all), torch.cat(labels_all)


def fit_temperature(logits: torch.Tensor, labels: torch.Tensor) -> float:
    log_t = nn.Parameter(torch.zeros(()))
    optimizer = torch.optim.LBFGS([log_t], lr=0.1, max_iter=50)
    loss_fn = nn.CrossEntropyLoss()

    def step() -> torch.Tensor:
        optimizer.zero_grad()
        loss = loss_fn(logits / log_t.exp().clamp(min=0.05), labels)
        loss.backward()
        return loss

    optimizer.step(step)
    return float(log_t.exp().clamp(min=0.05))


def score(logits: torch.Tensor, labels: torch.Tensor, names: list[str], temperature: float) -> dict:
    scaled = torch.softmax(logits / temperature, dim=1)
    top3 = torch.topk(scaled, k=min(3, scaled.size(1)), dim=1).indices
    predicted = top3[:, 0]
    known = scaled.max(dim=1).values >= THRESHOLD
    precision, recall, _, support = precision_recall_fscore_support(
        labels.numpy(),
        predicted.numpy(),
        labels=list(range(len(names))),
        zero_division=0,
    )
    per_class = []
    for index, name in enumerate(names):
        per_class.append(
            {
                "name": name,
                "precision": round(float(precision[index]), 4),
                "recall": round(float(recall[index]), 4),
                "support": int(support[index]),
            }
        )
    correct = predicted.eq(labels)
    top3_hit = top3.eq(labels.unsqueeze(1)).any(dim=1)
    accepted = known
    return {
        "threshold": THRESHOLD,
        "temperature": temperature,
        "images": int(labels.size(0)),
        "top1_accuracy": round(float(correct.float().mean()), 4),
        "top3_accuracy": round(float(top3_hit.float().mean()), 4),
        "accepted_rate": round(float(accepted.float().mean()), 4),
        "accepted_top1_accuracy": round(float(correct[accepted].float().mean()) if accepted.any() else 0.0, 4),
        "per_class": per_class,
    }


def write_card(metrics: dict, names: list[str]) -> None:
    lines = [
        "# Disease model card",
        "",
        "Backbone: torchvision MobileNetV3 Small, fine-tuned on the PlantVillage color images.",
        "Licence of the training images: CC BY-SA 3.0.",
        f"Epochs trained: {metrics.get('epochs', 'not recorded')}",
        "The test numbers below were measured on a 10 percent holdout taken from those lab photos.",
        "They are not phone-photo accuracy. Field sets are not included until that script is run.",
        "",
        f"Images in the holdout: {metrics['images']}",
        f"Top-1 accuracy: {metrics['top1_accuracy']}",
        f"Top-3 accuracy: {metrics['top3_accuracy']}",
        f"Temperature: {metrics['temperature']}",
        f"Share of images at or above {THRESHOLD:.2f} confidence: {metrics['accepted_rate']}",
        f"Top-1 accuracy on that accepted share: {metrics['accepted_top1_accuracy']}",
        "",
        "Classes: " + str(len(names)),
        "",
        "A confidence under 0.60 is returned as unknown. No cure is attached by this model.",
        "Known limit: lab leaves on a plain background do not look like a phone photo in a room.",
    ]
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "DISEASE_MODEL_CARD.md").write_text("\n".join(lines) + "\n")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--epochs", type=int, default=5)
    parser.add_argument("--batch-size", type=int, default=64)
    parser.add_argument("--image-size", type=int, default=224)
    args = parser.parse_args()
    if not (READY / "train").exists():
        raise SystemExit("Run prepare.py after PlantVillage has downloaded.")
    device = device_name()
    print(f"device {device}")
    train_loader, val_loader, test_loader, names = loaders(args.image_size, args.batch_size)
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
    metrics["epochs"] = args.epochs
    OUT.mkdir(parents=True, exist_ok=True)
    torch.save({"state_dict": model.cpu().state_dict(), "classes": names}, OUT / "disease.pt")
    (OUT / "disease_metrics.json").write_text(json.dumps(metrics, indent=2))
    (OUT / "disease_temperature.json").write_text(json.dumps({"temperature": temperature}))
    write_card(metrics, names)
    print(json.dumps({key: metrics[key] for key in metrics if key != "per_class"}, indent=2))


if __name__ == "__main__":
    main()
