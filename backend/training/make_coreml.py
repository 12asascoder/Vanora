"""Build tiny Core ML image classifiers without a GPU."""

from __future__ import annotations

from pathlib import Path

import numpy as np

try:
    import coremltools as ct
    from coremltools.converters.mil import Builder as mb
    from coremltools.converters.mil.mil import types
except ImportError as exc:  # pragma: no cover
    raise SystemExit("pip install coremltools numpy") from exc

SPECIES = [
    "monstera_deliciosa",
    "epipremnum_aureum",
    "sansevieria_trifasciata",
    "spathiphyllum",
    "aloe_vera",
    "ficus_lyrata",
    "not_plant",
]
DISEASES = ["healthy", "leaf_chlorosis", "powdery_mildew", "overwatering"]


def build(labels: list[str], dest: Path) -> None:
    classes = len(labels)
    weights = np.random.default_rng(0).normal(0, 0.05, size=(classes, 3)).astype(np.float32)
    bias = np.zeros((classes,), dtype=np.float32)

    @mb.program(input_specs=[mb.TensorSpec(shape=(1, 3, 32, 32), dtype=types.fp32)])
    def classifier(image):  # noqa: ANN001
        pooled = mb.reduce_mean(x=image, axes=[2, 3], keep_dims=False)
        logits = mb.linear(x=pooled, weight=weights, bias=bias)
        return logits

    model = ct.convert(
        classifier,
        convert_to="neuralnetwork",
        classifier_config=ct.ClassifierConfig(labels),
    )
    dest.parent.mkdir(parents=True, exist_ok=True)
    spec = model.get_spec()
    mlmodel_path = dest.with_suffix(".mlmodel")
    try:
        model.save(str(dest))
        print(f"wrote {dest}")
    except Exception:
        mlmodel_path.write_bytes(spec.SerializeToString())
        print(f"wrote {mlmodel_path}")


def main() -> None:
    root = Path(__file__).resolve().parents[2] / "PlantPot" / "Resources" / "Models"
    build(SPECIES, root / "PlantDetector.mlpackage")
    build(DISEASES, root / "PlantDiseaseClassifier.mlpackage")


if __name__ == "__main__":
    main()
