"""Turn downloaded archives into train, validation, and held-out test folders.

The official PlantVillage test list is never copied into the training folder.
PlantDoc, PlantSeg, and PlantWild stay in field-test folders.

PlantNet-300K:
  v1.0 / v1.1 unpack to data/ready/plantnet300k/v1.x with train/val/test class folders
  v2.0 unpacks numeric species folders; this script also builds named class links
"""

from __future__ import annotations

import csv
import json
import random
import re
import shutil
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
READY = ROOT / "data" / "ready"

PLANTNET_ARCHIVES = [
    {
        "version": "v1.0",
        "archive": RAW / "plantnet_300K_v1.0.zip",
        "bytes": 31654430714,
        "dest": READY / "plantnet300k" / "v1.0",
    },
    {
        "version": "v1.1",
        "archive": RAW / "plantnet_300K_v1.1.zip",
        "bytes": 31670505069,
        "dest": READY / "plantnet300k" / "v1.1",
        # Historical path used by older train_species.py runs.
        "legacy_archive": RAW / "plantnet_300K.zip",
        "legacy_dest": READY / "plantnet300k",
    },
    {
        "version": "v2.0",
        "archive": RAW / "plantnet_300K_v2_images.zip",
        "bytes": 41819638938,
        "dest": READY / "plantnet300k" / "v2.0",
        "meta_dir": RAW / "plantnet300k" / "v2.0",
    },
]


def unzip(archive: Path, destination: Path) -> bool:
    if destination.exists() and any(destination.iterdir()):
        print(f"already unpacked: {destination}")
        return True
    if not archive.exists() or archive.stat().st_size < 1_000_000:
        print(f"missing archive: {archive}")
        return False
    destination.mkdir(parents=True, exist_ok=True)
    print(f"unpacking {archive.name} -> {destination}")
    try:
        with zipfile.ZipFile(archive) as packed:
            packed.extractall(destination)
    except zipfile.BadZipFile:
        print(f"incomplete archive, left for a later run: {archive.name}")
        return False
    return True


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


def slugify(name: str) -> str:
    text = name.strip().lower().replace(" ", "_")
    text = re.sub(r"[^a-z0-9_\-]+", "", text)
    text = re.sub(r"_+", "_", text).strip("_")
    return text or "unknown_species"


def load_species_names(meta_csv: Path) -> dict[str, str]:
    """Map zero-padded species_id folder names to readable class labels."""
    mapping: dict[str, str] = {}
    with meta_csv.open(newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        for row in reader:
            species_id = int(row["species_id"])
            label = slugify(row.get("species") or row.get("full_species") or str(species_id))
            mapping[f"{species_id:04d}"] = label
            mapping[str(species_id)] = label
    return mapping


def find_split_roots(start: Path) -> dict[str, Path]:
    found: dict[str, Path] = {}
    for name in ("train", "val", "test"):
        matches = [path for path in start.rglob(name) if path.is_dir()]
        # Prefer shallowest match that contains class subfolders.
        matches.sort(key=lambda path: len(path.parts))
        for candidate in matches:
            if any(child.is_dir() for child in candidate.iterdir()):
                found[name] = candidate
                break
        if name not in found:
            alt = [path for path in start.rglob(f"images_{name}") if path.is_dir()]
            alt.sort(key=lambda path: len(path.parts))
            for candidate in alt:
                if any(child.is_dir() for child in candidate.iterdir()):
                    found[name] = candidate
                    break
    return found


def link_named_classes(version_root: Path, id_to_name: dict[str, str], dest: Path) -> dict:
    splits = find_split_roots(version_root)
    if len(splits) < 3:
        print(f"v2 split folders incomplete under {version_root}: {sorted(splits)}")
        return {}
    counts = {"train": 0, "val": 0, "test": 0}
    class_names: set[str] = set()
    for split, root in splits.items():
        for class_dir in sorted(path for path in root.iterdir() if path.is_dir()):
            label = id_to_name.get(class_dir.name) or id_to_name.get(class_dir.name.lstrip("0") or "0")
            if label is None:
                label = slugify(class_dir.name)
            class_names.add(label)
            out = dest / split / label
            out.mkdir(parents=True, exist_ok=True)
            for image in class_dir.iterdir():
                if image.suffix.lower() not in {".jpg", ".jpeg", ".png", ".webp"}:
                    continue
                target = out / image.name
                if not target.exists():
                    target.symlink_to(image.resolve())
                counts[split] += 1
    manifest = {
        "source": "Pl@ntNet-300K-v2",
        "licence": "CC BY 4.0",
        "url": "https://zenodo.org/records/10419064",
        "classes": sorted(class_names),
        "counts": counts,
    }
    (dest / "manifest.json").write_text(json.dumps(manifest, indent=2))
    print(f"v2 named classes: {len(class_names)} species, counts={counts}")
    return counts


def prepare_plantnet() -> None:
    for item in PLANTNET_ARCHIVES:
        archive = item["archive"]
        if not archive.exists() and item.get("legacy_archive"):
            legacy = item["legacy_archive"]
            if legacy.exists() and legacy.stat().st_size == item["bytes"]:
                archive = legacy

        if not archive.exists():
            print(f"skip PlantNet {item['version']}: archive not downloaded")
            continue
        size = archive.stat().st_size
        if size != item["bytes"]:
            print(f"PlantNet {item['version']} zip incomplete ({size} != {item['bytes']}), not unpacking")
            continue

        dest = item["dest"]
        ok = unzip(archive, dest)
        if not ok:
            continue

        # Keep a stable path for the historical v1.1 layout if that was the only unpack.
        if item["version"] == "v1.1":
            legacy_dest = item.get("legacy_dest")
            if legacy_dest and legacy_dest != dest and not (legacy_dest / "train").exists():
                # If unpack nested oddly, leave finders in train_species to locate splits.
                pass

        if item["version"] == "v2.0":
            meta_dir = item["meta_dir"]
            species_csv = meta_dir / "species_metadata.csv"
            if not species_csv.exists():
                print("v2 species_metadata.csv missing; run: python training/download.py plantnet300k-v2-species")
                continue
            names = load_species_names(species_csv)
            named = READY / "plantnet300k" / "v2.0_named"
            link_named_classes(dest, names, named)


def main() -> None:
    READY.mkdir(parents=True, exist_ok=True)
    prepare_plantvillage()
    unzip(RAW / "plantseg.zip", READY / "plantseg")
    unzip(RAW / "plantwild.zip", READY / "plantwild")
    unzip(RAW / "plantdoc.zip", READY / "plantdoc")
    prepare_plantnet()


if __name__ == "__main__":
    main()
