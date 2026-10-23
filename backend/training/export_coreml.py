"""Export the trained disease network to Core ML for on-device camera hints."""

from __future__ import annotations

import json
import sys
from pathlib import Path

import torch
import torch.nn as nn
from torchvision import models

ROOT = Path(__file__).resolve().parents[1]
WEIGHTS = ROOT / "data" / "models" / "disease.pt"
OUTPUT = ROOT / "data" / "models" / "PlantDetector.mlpackage"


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


def main() -> None:
    if not WEIGHTS.exists():
        print("disease.pt is missing, so nothing was exported.", file=sys.stderr)
        sys.exit(1)
    try:
        import coremltools as ct
    except ImportError:
        print("coremltools is not installed, so the Core ML package was not exported.", file=sys.stderr)
        sys.exit(1)
    saved = torch.load(WEIGHTS, map_location="cpu")
    classes = saved["classes"]
    temperature = 1.0
    temp_path = WEIGHTS.parent / "disease_temperature.json"
    if temp_path.exists():
        temperature = float(json.loads(temp_path.read_text())["temperature"])
    backbone = models.mobilenet_v3_small(weights=None)
    backbone.classifier[3] = nn.Linear(backbone.classifier[3].in_features, len(classes))
    backbone.load_state_dict(saved["state_dict"])
    model = CalibratedModel(backbone, temperature).eval()
    example = torch.zeros(1, 3, 224, 224)
    traced = torch.jit.trace(model, example)
    mlmodel = ct.convert(
        traced,
        inputs=[ct.ImageType(name="image", shape=example.shape, scale=1 / 255.0)],
        classifier_config=ct.ClassifierConfig(classes),
    )
    mlmodel.save(str(OUTPUT))
    print(f"wrote {OUTPUT}")


if __name__ == "__main__":
    main()
