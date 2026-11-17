"""Show that disease.pt (PyTorch, used by the backend) and PlantDiseaseClassifier.mlmodel (Core ML, used
on the iPhone) are the same trained model: run one leaf photo through both and print their top-3 side by side.

    cd backend && .venv/bin/python scripts/compare_models.py path/to/leaf.jpg
    cd backend && .venv/bin/python scripts/compare_models.py        # picks one test photo per class
"""
import subprocess
import sys
from pathlib import Path

import torch
from PIL import Image
from torch import nn
from torchvision import models, transforms

ROOT = Path(__file__).resolve().parents[1]
MODELS = ROOT / "data" / "models"
TEST = ROOT / "data" / "ready" / "disease" / "test"


def load_torch():
    saved = torch.load(MODELS / "disease.pt", map_location="cpu", weights_only=False)
    model = models.mobilenet_v3_small(weights=None)
    model.classifier[3] = nn.Linear(model.classifier[3].in_features, len(saved["classes"]))
    model.load_state_dict(saved["state_dict"])
    return model.eval(), saved["classes"]


def torch_top3(model, classes, image):
    tensor = transforms.Compose([
        transforms.Resize(256), transforms.CenterCrop(224), transforms.ToTensor(),
        transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225]),
    ])(image).unsqueeze(0)
    with torch.no_grad():
        probs = torch.softmax(model(tensor), dim=1)[0]
    top = torch.topk(probs, 3)
    return [(classes[i], float(p)) for p, i in zip(top.values, top.indices)]


def coreml_top3_all(paths):
    """Core ML predictions via macOS's own Core ML (coreml_predict.swift), keyed by path."""
    script = Path(__file__).with_name("coreml_predict.swift")
    out = subprocess.run(
        ["swift", str(script), str(MODELS / "PlantDiseaseClassifier.mlmodel"), *map(str, paths)],
        capture_output=True, text=True, check=True,
    ).stdout
    results = {}
    for line in out.splitlines():
        path, _, pairs = line.partition("\t")
        names, logits = zip(*((n, float(v)) for n, v in (p.rsplit("=", 1) for p in pairs.split(";"))))
        # The Core ML output holds raw scores (logits); softmax them like the app does.
        probs = torch.softmax(torch.tensor(logits), dim=0)
        top = torch.topk(probs, 3)
        results[path] = [(names[i], float(p)) for p, i in zip(top.values, top.indices)]
    return results


def main():
    model, classes = load_torch()
    if len(sys.argv) > 1:
        photos = [Path(p) for p in sys.argv[1:]]
    else:
        photos = [next(folder.iterdir()) for folder in sorted(TEST.iterdir())[:6] if folder.is_dir()]

    coreml = coreml_top3_all(photos)
    agree = 0
    for photo in photos:
        image = Image.open(photo).convert("RGB")
        a, b = torch_top3(model, classes, image), coreml[str(photo)]
        agree += a[0][0] == b[0][0]
        print(f"\n{photo.parent.name}/{photo.name}")
        print(f"  {'PyTorch (disease.pt)':<48} Core ML (PlantDiseaseClassifier.mlmodel)")
        for (n1, p1), (n2, p2) in zip(a, b):
            print(f"  {n1[:38]:<38} {p1:6.1%}   {n2[:38]:<38} {p2:6.1%}")
    print(f"\nSame top answer on {agree} of {len(photos)} photos.")


if __name__ == "__main__":
    main()
