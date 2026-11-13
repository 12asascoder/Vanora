"""Export trained PyTorch checkpoints to Core ML for on-device camera hints.

- species.pt  -> PlantDetector.mlmodel          (PlantNet-300K species ID)
- disease.pt  -> PlantDiseaseClassifier.mlmodel (PlantVillage disease ID)

If species.pt is missing, PlantDetector is filled from disease.pt so the app
still has a working pair (previous behaviour).
"""

from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

import torch
import torch.nn as nn
from torchvision import models

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parent
MODELS = ROOT / "data" / "models"
IOS_MODELS = REPO / "PlantPot" / "Resources" / "Models"

SPECIES_WEIGHTS = MODELS / "species.pt"
DISEASE_WEIGHTS = MODELS / "disease.pt"


class CalibratedModel(nn.Module):
    """Match the training preprocess, then divide logits by the fitted temperature."""

    def __init__(self, backbone: nn.Module, temperature: float) -> None:
        super().__init__()
        self.backbone = backbone
        self.register_buffer("mean", torch.tensor([0.485, 0.456, 0.406]).view(1, 3, 1, 1))
        self.register_buffer("std", torch.tensor([0.229, 0.224, 0.225]).view(1, 3, 1, 1))
        self.temperature = temperature

    def forward(self, pixels: torch.Tensor) -> torch.Tensor:
        normalized = (pixels - self.mean) / self.std
        return self.backbone(normalized) / self.temperature


def load_network(weights: Path, temperature_name: str) -> tuple[nn.Module, list[str]]:
    saved = torch.load(weights, map_location="cpu")
    classes = saved["classes"]
    temperature = 1.0
    temp_path = weights.parent / temperature_name
    if temp_path.exists():
        temperature = float(json.loads(temp_path.read_text())["temperature"])
    backbone = models.mobilenet_v3_small(weights=None)
    backbone.classifier[3] = nn.Linear(backbone.classifier[3].in_features, len(classes))
    backbone.load_state_dict(saved["state_dict"])
    return CalibratedModel(backbone, temperature).eval(), classes


def convert(model: nn.Module, classes: list[str]):
    import coremltools as ct

    example = torch.zeros(1, 3, 224, 224)
    traced = torch.jit.trace(model, example)
    return ct.convert(
        traced,
        inputs=[ct.ImageType(name="image", shape=example.shape, scale=1 / 255.0)],
        classifier_config=ct.ClassifierConfig(classes),
        convert_to="neuralnetwork",
    )


def write_model(mlmodel, dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    package = dest.with_suffix(".mlpackage")
    if package.exists():
        shutil.rmtree(package)
    mlmodel.save(str(dest))
    print(f"wrote {dest}")


def export_one(weights: Path, temperature_name: str, destinations: list[Path], label: str) -> None:
    network, classes = load_network(weights, temperature_name)
    print(f"exporting {label}: {len(classes)} classes from {weights.name}")
    mlmodel = convert(network, classes)
    for dest in destinations:
        write_model(mlmodel, dest)


def main() -> None:
    try:
        import coremltools as ct  # noqa: F401
    except ImportError:
        print("coremltools is not installed, so the Core ML package was not exported.", file=sys.stderr)
        sys.exit(1)

    if not DISEASE_WEIGHTS.exists() and not SPECIES_WEIGHTS.exists():
        print("Neither disease.pt nor species.pt found; nothing to export.", file=sys.stderr)
        sys.exit(1)

    detector_dests = [
        MODELS / "PlantDetector.mlmodel",
        IOS_MODELS / "PlantDetector.mlmodel",
    ]
    disease_dests = [
        MODELS / "PlantDiseaseClassifier.mlmodel",
        IOS_MODELS / "PlantDiseaseClassifier.mlmodel",
    ]

    if SPECIES_WEIGHTS.exists():
        export_one(SPECIES_WEIGHTS, "species_temperature.json", detector_dests, "PlantDetector")
    elif DISEASE_WEIGHTS.exists():
        print("species.pt missing; PlantDetector will reuse disease.pt (legacy fallback).")
        export_one(DISEASE_WEIGHTS, "disease_temperature.json", detector_dests, "PlantDetector")

    if DISEASE_WEIGHTS.exists():
        export_one(DISEASE_WEIGHTS, "disease_temperature.json", disease_dests, "PlantDiseaseClassifier")
    else:
        print("disease.pt missing; PlantDiseaseClassifier was not updated.", file=sys.stderr)

    leftover = REPO / "PlantPot" / "PlantDetector.mlpackage"
    if leftover.exists():
        shutil.rmtree(leftover)


if __name__ == "__main__":
    main()
