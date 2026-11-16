#!/usr/bin/env python3
"""Copy / validate the Sprout purpose plant DB into PlantPot/Resources."""

from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "PlantPot" / "Resources" / "purpose_plants.json"
PURPOSE_KEYS = {
    "cleanerAir",
    "foodFromMyGarden",
    "beautifulGreenery",
    "flowersAndColour",
    "healingHerbs",
    "easyToLookAfter",
}


def load(path: Path) -> list[dict]:
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, list):
        raise SystemExit(f"Expected a JSON array in {path}")
    return data


def validate(plants: list[dict]) -> None:
    if len(plants) < 1:
        raise SystemExit("purpose plant DB is empty")
    for plant in plants:
        if not plant.get("id") or not plant.get("name"):
            raise SystemExit(f"Plant missing id/name: {plant!r}")
        for suggestion in plant.get("suggestions") or []:
            purpose = suggestion.get("purpose")
            if purpose not in PURPOSE_KEYS:
                raise SystemExit(f"Unknown purpose {purpose!r} on {plant['id']}")


def main() -> None:
    src = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / ".scratch" / "files-2" / "plants.json"
    if not src.exists():
        raise SystemExit(f"Source not found: {src}")
    plants = load(src)
    validate(plants)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(src, OUT)
    suggestions = sum(len(p.get("suggestions") or []) for p in plants)
    print(f"wrote {OUT} ({len(plants)} plants, {suggestions} suggestions)")


if __name__ == "__main__":
    main()
