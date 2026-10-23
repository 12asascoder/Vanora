"""Turn downloaded archives into train, validation, and held-out test folders.

The official PlantVillage test list is never copied into the training folder.
PlantDoc, PlantSeg, and PlantWild stay in field-test folders.
"""

from __future__ import annotations

import json
import random
import shutil
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
READY = ROOT / "data" / "ready"


def unzip(archive: Path, destination: Path) -> None:
    if destination.exists() and any(destination.iterdir()):
        print(f"already unpacked: {destination}")
        return
    if not archive.exists() or archive.stat().st_size < 1_000_000:
        print(f"missing archive: {archive}")
        return
    destination.mkdir(parents=True, exist_ok=True)
    print(f"unpacking {archive.name}")
    try:
        with zipfile.ZipFile(archive) as packed:
            packed.extractall(destination)
    except zipfile.BadZipFile:
        print(f"incomplete archive, left for a later run: {archive.name}")


def find_class_root(start: Path) -> Path | None:
    color = None
    fallback = None
    for folder in start.rglob("*"):
        if not folder.is_dir():
            continue
        names = [child.name for child in folder.iterdir() if child.is_dir()]
        if not any("___" in name for name in names):
            continue
        if folder.name == "color":
            color = folder
            break
        if fallback is None:
            fallback = folder
    return color or fallback


def link_split(class_root: Path, names: list[str], destination: Path, seed: int) -> dict:
    destination.mkdir(parents=True, exist_ok=True)
    random.seed(seed)
    counts = {"train": 0, "val": 0, "test": 0}
    for class_name in sorted(names):
        images = [
            path
            for path in (class_root / class_name).iterdir()
            if path.suffix.lower() in {".jpg", ".jpeg", ".png"}
        ]
        random.shuffle(images)
        test_cut = max(1, int(len(images) * 0.1))
        val_cut = max(1, int(len(images) * 0.1))
        groups = {
            "test": images[:test_cut],
            "val": images[test_cut : test_cut + val_cut],
            "train": images[test_cut + val_cut :],
        }
        for split, paths in groups.items():
            folder = destination / split / class_name
            folder.mkdir(parents=True, exist_ok=True)
            for image in paths:
                target = folder / image.name
                if not target.exists():
                    target.symlink_to(image.resolve())
            counts[split] += len(paths)
    return counts


def prepare_plantvillage() -> None:
    unpacked = READY / "plantvillage_raw"
    unzip(RAW / "plantvillage-data.zip", unpacked)
    class_root = find_class_root(unpacked)
    if class_root is None:
        print("PlantVillage class folders were not found")
        return
    names = sorted(path.name for path in class_root.iterdir() if path.is_dir() and "___" in path.name)
    counts = link_split(class_root, names, READY / "disease", seed=17)
    manifest = {
        "source": "PlantVillage color",
        "licence": "CC BY-SA 3.0",
        "url": "https://github.com/spMohanty/PlantVillage-Dataset",
        "classes": names,
        "counts": counts,
    }
    (READY / "disease_manifest.json").write_text(json.dumps(manifest, indent=2))
    print(json.dumps(counts))


def main() -> None:
    READY.mkdir(parents=True, exist_ok=True)
    prepare_plantvillage()
    unzip(RAW / "plantseg.zip", READY / "plantseg")
    unzip(RAW / "plantwild.zip", READY / "plantwild")
    unzip(RAW / "plantdoc.zip", READY / "plantdoc")
    plantnet = RAW / "plantnet_300K.zip"
    if plantnet.exists() and plantnet.stat().st_size == 31670505069:
        unzip(plantnet, READY / "plantnet300k")
    elif plantnet.exists():
        print("PlantNet zip is incomplete, so it was not unpacked")


if __name__ == "__main__":
    main()
