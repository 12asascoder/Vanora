"""Download the image sets used to train and test Sprouts.

PlantNet-300K must be Zenodo record 5645731, version 1.1.
New Plant Diseases on Kaggle is skipped because it is an augmented copy of PlantVillage.
"""

from __future__ import annotations

import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"

# Sizes are the published file sizes. A mismatch means the wrong file was saved.
DATASETS = [
    {
        "name": "plantvillage",
        "url": "https://huggingface.co/datasets/mohanty/PlantVillage/resolve/main/data.zip",
        "file": "plantvillage-data.zip",
        "bytes": None,
        "licence": "CC BY-SA 3.0",
        "role": "train",
    },
    {
        "name": "plantseg",
        "url": "https://zenodo.org/records/16665770/files/Plantseg.zip?download=1",
        "file": "plantseg.zip",
        "bytes": 1691076634,
        "licence": "see Zenodo record 16665770",
        "role": "field-test",
    },
    {
        "name": "plantwild",
        "url": "https://huggingface.co/datasets/uqtwei2/PlantWild/resolve/main/plantwild.zip",
        "file": "plantwild.zip",
        "bytes": None,
        "licence": "CC BY-NC-ND 4.0",
        "role": "field-test-only",
    },
    {
        "name": "plantdoc",
        "url": "https://github.com/pratikkayal/PlantDoc-Dataset/archive/refs/heads/master.zip",
        "file": "plantdoc.zip",
        "bytes": None,
        "licence": "CC BY 4.0",
        "role": "field-test",
    },
    {
        "name": "plantnet300k-v1.1",
        "url": "https://zenodo.org/records/5645731/files/plantnet_300K.zip?download=1",
        "file": "plantnet_300K.zip",
        "bytes": 31670505069,
        "licence": "see Zenodo record 5645731 version 1.1",
        "role": "species-train",
    },
    {
        "name": "plantnet300k-v2",
        "url": "https://zenodo.org/records/10419064/files/images.zip?download=1",
        "file": "plantnet_300K_v2_images.zip",
        "bytes": 41819638938,
        "licence": "see Zenodo record 10419064",
        "role": "species-train-later",
    },
]


def download(item: dict) -> None:
    RAW.mkdir(parents=True, exist_ok=True)
    destination = RAW / item["file"]
    if destination.exists() and item["bytes"] and destination.stat().st_size == item["bytes"]:
        print(f"already complete: {destination.name}")
        return
    print(f"downloading {item['name']} -> {destination}")
    urllib.request.urlretrieve(item["url"], destination)
    size = destination.stat().st_size
    expected = item["bytes"]
    if expected and size != expected:
        print(f"size mismatch for {item['name']}: got {size}, expected {expected}", file=sys.stderr)
        sys.exit(1)
    print(f"saved {item['name']} ({size} bytes), licence: {item['licence']}, role: {item['role']}")


def main() -> None:
    names = set(sys.argv[1:])
    for item in DATASETS:
        if names and item["name"] not in names:
            continue
        download(item)


if __name__ == "__main__":
    main()
