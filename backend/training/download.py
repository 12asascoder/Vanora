"""Download the image sets used to train and test Plant Pot.

PlantNet-300K has three Zenodo versions under concept DOI 10.5281/zenodo.4726652:
  v1.0  record 4726653  (~31.7 GB)
  v1.1  record 5645731  (~31.7 GB)
  v2.0  record 10419064 (~41.8 GB images + metadata)

Pass names to download a subset, e.g.:
  python training/download.py plantnet300k-v2 plantnet300k-v1.1 plantnet300k-v1.0
  python training/download.py plantnet-all
"""

from __future__ import annotations

import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
PLANTNET_DIR = RAW / "plantnet300k"

# Published byte sizes. A mismatch means the wrong or incomplete file was saved.
DATASETS = [
    {
        "name": "plantvillage",
        "url": "https://huggingface.co/datasets/mohanty/PlantVillage/resolve/main/data.zip",
        "file": "plantvillage-data.zip",
        "bytes": None,
        "licence": "CC BY-SA 3.0",
        "role": "disease-train",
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
    # Newest / best labels first so a disk-full stop still leaves a trainable set.
    {
        "name": "plantnet300k-v2-readme",
        "url": "https://zenodo.org/records/10419064/files/README.md?download=1",
        "file": "plantnet300k/v2.0/README.md",
        "bytes": 5029,
        "licence": "CC BY 4.0 — Zenodo 10419064",
        "role": "species-meta",
        "group": "plantnet",
    },
    {
        "name": "plantnet300k-v2-species",
        "url": "https://zenodo.org/records/10419064/files/species_metadata.csv?download=1",
        "file": "plantnet300k/v2.0/species_metadata.csv",
        "bytes": 106651,
        "licence": "CC BY 4.0 — Zenodo 10419064",
        "role": "species-meta",
        "group": "plantnet",
    },
    {
        "name": "plantnet300k-v2-meta",
        "url": "https://zenodo.org/records/10419064/files/plantnet300K_metadata.csv?download=1",
        "file": "plantnet300k/v2.0/plantnet300K_metadata.csv",
        "bytes": 27738434,
        "licence": "CC BY 4.0 — Zenodo 10419064",
        "role": "species-meta",
        "group": "plantnet",
    },
    {
        "name": "plantnet300k-v2",
        "url": "https://zenodo.org/records/10419064/files/images.zip?download=1",
        "file": "plantnet_300K_v2_images.zip",
        "bytes": 41819638938,
        "licence": "CC BY 4.0 — Zenodo 10419064",
        "role": "species-train",
        "group": "plantnet",
    },
    {
        "name": "plantnet300k-v1.1",
        "url": "https://zenodo.org/records/5645731/files/plantnet_300K.zip?download=1",
        "file": "plantnet_300K_v1.1.zip",
        "bytes": 31670505069,
        "licence": "CC BY 4.0 — Zenodo 5645731",
        "role": "species-train",
        "group": "plantnet",
        # Keep the historical filename as a symlink target for older scripts.
        "also_as": "plantnet_300K.zip",
    },
    {
        "name": "plantnet300k-v1.0",
        "url": "https://zenodo.org/records/4726653/files/plantnet_300K.zip?download=1",
        "file": "plantnet_300K_v1.0.zip",
        "bytes": 31654430714,
        "licence": "CC BY 4.0 — Zenodo 4726653",
        "role": "species-train",
        "group": "plantnet",
    },
]

PLANTNET_ALL = [
    "plantnet300k-v2-readme",
    "plantnet300k-v2-species",
    "plantnet300k-v2-meta",
    "plantnet300k-v2",
    "plantnet300k-v1.1",
    "plantnet300k-v1.0",
]


def free_bytes(path: Path) -> int:
    usage = shutil.disk_usage(path if path.exists() else path.parent)
    return usage.free


def human(n: int | float) -> str:
    value = float(n)
    for unit in ("B", "KB", "MB", "GB", "TB"):
        if value < 1024 or unit == "TB":
            return f"{value:.1f} {unit}"
        value /= 1024
    return f"{n} B"


def resolve_names(argv: list[str]) -> set[str] | None:
    if not argv:
        return None
    names: set[str] = set()
    for arg in argv:
        if arg in {"plantnet-all", "plantnet300k-all", "all-plantnet"}:
            names.update(PLANTNET_ALL)
        else:
            names.add(arg)
    return names


def download(item: dict) -> None:
    RAW.mkdir(parents=True, exist_ok=True)
    destination = RAW / item["file"]
    destination.parent.mkdir(parents=True, exist_ok=True)
    expected = item["bytes"]
    if destination.exists() and expected and destination.stat().st_size == expected:
        print(f"already complete: {destination}")
        _maybe_alias(item, destination)
        return
    if destination.exists() and expected and destination.stat().st_size > expected:
        print(f"removing oversized file for {item['name']}", file=sys.stderr)
        destination.unlink()

    need = expected or 0
    have = free_bytes(RAW)
    already = destination.stat().st_size if destination.exists() else 0
    remaining = max(need - already, 0)
    # Leave ~8 GB headroom for OS + unpack staging.
    headroom = 8 * 1024**3
    if need and remaining + headroom > have:
        print(
            f"not enough free disk for {item['name']}: need ~{human(remaining + headroom)}, "
            f"free {human(have)}. Free space or download fewer archives.",
            file=sys.stderr,
        )
        sys.exit(2)

    print(f"downloading {item['name']} -> {destination} ({human(need) if need else 'unknown size'})")
    # curl resumes partial files and prints a progress meter.
    cmd = [
        "curl",
        "-L",
        "--fail",
        "--retry",
        "5",
        "--retry-delay",
        "5",
        "-C",
        "-",
        "-o",
        str(destination),
        item["url"],
    ]
    result = subprocess.run(cmd, check=False)
    if result.returncode not in (0, 33):  # 33 = resume past end / already complete on some curls
        print(f"download failed for {item['name']} (curl exit {result.returncode})", file=sys.stderr)
        sys.exit(1)

    size = destination.stat().st_size if destination.exists() else 0
    if expected and size != expected:
        print(f"size mismatch for {item['name']}: got {size}, expected {expected}", file=sys.stderr)
        sys.exit(1)
    print(f"saved {item['name']} ({size} bytes), licence: {item['licence']}, role: {item['role']}")
    _maybe_alias(item, destination)


def _maybe_alias(item: dict, destination: Path) -> None:
    alias = item.get("also_as")
    if not alias:
        return
    link = RAW / alias
    if link.exists() or link.is_symlink():
        if link.resolve() == destination.resolve():
            return
        if link.is_symlink() or link.stat().st_size != destination.stat().st_size:
            link.unlink()
        else:
            return
    try:
        link.symlink_to(destination.name)
    except OSError:
        shutil.copy2(destination, link)


def main() -> None:
    names = resolve_names(sys.argv[1:])
    selected = [item for item in DATASETS if names is None or item["name"] in names]
    if names:
        unknown = names - {item["name"] for item in DATASETS} - {"plantnet-all", "plantnet300k-all", "all-plantnet"}
        # plantnet-all expands before this check via resolve_names
        unknown = {n for n in (sys.argv[1:] if sys.argv[1:] else []) if n not in PLANTNET_ALL and n not in {i["name"] for i in DATASETS} and n not in {"plantnet-all", "plantnet300k-all", "all-plantnet"}}
        if unknown:
            print(f"unknown dataset name(s): {', '.join(sorted(unknown))}", file=sys.stderr)
            sys.exit(1)
    if not selected:
        print("no datasets selected", file=sys.stderr)
        sys.exit(1)

    plantnet = [item for item in selected if item.get("group") == "plantnet" and item.get("bytes")]
    total = sum(item["bytes"] for item in plantnet)
    if total:
        print(f"PlantNet archives in this run: {human(total)}; free disk: {human(free_bytes(RAW))}")

    for item in selected:
        download(item)


if __name__ == "__main__":
    main()
