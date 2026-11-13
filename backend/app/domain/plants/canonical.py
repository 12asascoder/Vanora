from __future__ import annotations

import json
from datetime import date, datetime, timezone
from functools import lru_cache
from pathlib import Path
from typing import Any

from pydantic import BaseModel, Field

CONFIG_PATH = Path(__file__).resolve().parents[3] / "config" / "intelligence.json"
SEED_PATH = Path(__file__).resolve().parents[3] / "data" / "recommendation_seed.json"


class SourceRef(BaseModel):
    source_id: str
    retrieved_at: str = Field(default_factory=lambda: datetime.now(timezone.utc).date().isoformat())
    license: str = ""
    url: str | None = None


class FieldValue(BaseModel):
    """One factual field with provenance and confidence."""

    value: Any
    raw_value: Any | None = None
    confidence: float = 0.0
    conflict: bool = False
    sources: list[SourceRef] = Field(default_factory=list)
    last_verified: str | None = None
    unit: str | None = None


class CanonicalPlant(BaseModel):
    id: str
    scientific_name: str
    common_names: list[str] = Field(default_factory=list)
    synonyms: list[str] = Field(default_factory=list)
    image_ref: str = ""
    light_min_hours: FieldValue | None = None
    light_max_hours: FieldValue | None = None
    water_needs: FieldValue | None = None
    water_interval_days: FieldValue | None = None
    water_ml: FieldValue | None = None
    humidity: FieldValue | None = None
    temp_min_c: FieldValue | None = None
    temp_max_c: FieldValue | None = None
    indoor_ok: FieldValue | None = None
    outdoor_ok: FieldValue | None = None
    mature_size_cm: FieldValue | None = None
    purposes: dict[str, FieldValue] = Field(default_factory=dict)
    spaces: FieldValue | None = None
    difficulty: FieldValue | None = None
    toxic_to_pets: FieldValue | None = None
    toxic_to_humans: FieldValue | None = None
    edible: FieldValue | None = None
    invasive_regions: FieldValue | None = None
    climate_zones: FieldValue | None = None
    care_summary: FieldValue | None = None
    overall_confidence: float = 0.0


@lru_cache(maxsize=1)
def load_config() -> dict[str, Any]:
    if CONFIG_PATH.exists():
        return json.loads(CONFIG_PATH.read_text())
    return {}


def _seed_source() -> SourceRef:
    return SourceRef(
        source_id="plantpot-seed",
        retrieved_at=date.today().isoformat(),
        license="App data",
    )


def _fv(value: Any, confidence: float, unit: str | None = None, raw: Any | None = None) -> FieldValue:
    cap = float(load_config().get("recommend", {}).get("seed_confidence_cap", 0.55))
    return FieldValue(
        value=value,
        raw_value=raw if raw is not None else value,
        confidence=min(float(confidence), cap),
        conflict=False,
        sources=[_seed_source()],
        last_verified=None,
        unit=unit,
    )


def provenanced_from_seed_plant(plant: dict[str, Any]) -> CanonicalPlant:
    """Wrap a recommendation-seed row as a canonical plant with capped confidence."""
    purposes_raw = plant.get("purposes") or {}
    purposes = {
        str(key): _fv(float(score), 0.5)
        for key, score in purposes_raw.items()
    }
    # Modest, evidence-graded air score — never claim room purification.
    if "air" in purposes:
        air = purposes["air"]
        purposes["air"] = air.model_copy(
            update={
                "value": min(float(air.value), 0.45),
                "confidence": min(air.confidence, 0.4),
                "sources": [
                    SourceRef(
                        source_id="nasa-clean-air",
                        license="Public research citation",
                        url="https://ntrs.nasa.gov/citations/19930073077",
                    ),
                    _seed_source(),
                ],
            }
        )

    toxic = bool(plant.get("toxicToPets", False))
    water_map = {"low": 14.0, "medium": 5.0, "high": 2.5}
    water_needs = str(plant.get("waterNeeds", "medium"))
    interval = water_map.get(water_needs, 5.0)

    return CanonicalPlant(
        id=str(plant.get("id", "")),
        scientific_name=str(plant.get("botanicalName") or plant.get("commonName") or ""),
        common_names=[str(plant.get("commonName", ""))],
        image_ref=str(plant.get("imageRef", "")),
        light_min_hours=_fv(float(plant.get("lightMinHours", 0)), 0.5, unit="hours"),
        light_max_hours=_fv(float(plant.get("lightMaxHours", 12)), 0.5, unit="hours"),
        water_needs=_fv(water_needs, 0.5),
        water_interval_days=_fv(interval, 0.45, unit="days"),
        water_ml=_fv(250, 0.35, unit="ml"),
        humidity=_fv(str(plant.get("humidity", "medium")), 0.45),
        temp_min_c=_fv(float(plant.get("tempMinC", 15)), 0.5, unit="C"),
        temp_max_c=_fv(float(plant.get("tempMaxC", 35)), 0.5, unit="C"),
        indoor_ok=_fv(bool(plant.get("indoorOk", False)), 0.5),
        outdoor_ok=_fv(bool(plant.get("outdoorOk", True)), 0.5),
        mature_size_cm=_fv(float(plant.get("matureSizeCm", 50)), 0.45, unit="cm"),
        purposes=purposes,
        spaces=_fv(list(plant.get("spaces", [])), 0.5),
        difficulty=_fv(str(plant.get("difficulty", "easy")), 0.5),
        toxic_to_pets=_fv(toxic, 0.55 if toxic else 0.4),
        toxic_to_humans=_fv(False, 0.2),
        edible=_fv("edible" in purposes_raw, 0.4),
        invasive_regions=_fv([], 0.2),
        climate_zones=_fv(list(plant.get("climateZones", [])), 0.45),
        care_summary=_fv(str(plant.get("careSummary", "")), 0.4),
        overall_confidence=0.45,
    )


def conflict_resolve(
    votes: list[FieldValue],
    *,
    safety_field: bool = False,
    prefer_lower: bool = False,
) -> FieldValue:
    """Merge source votes: majority / weighted confidence, flag conflicts, prefer safer values."""
    if not votes:
        return FieldValue(value=None, confidence=0.0, conflict=True)
    if len(votes) == 1:
        return votes[0]

    values = [v.value for v in votes]
    # Numeric conflict detection (bool is a subclass of int — exclude it)
    numeric = all(isinstance(v, (int, float)) and not isinstance(v, bool) for v in values)
    conflict = False
    if numeric:
        lo, hi = min(float(v) for v in values), max(float(v) for v in values)
        conflict = (hi - lo) > max(0.15 * abs(hi), 0.5)
        if prefer_lower or safety_field:
            chosen = lo
        else:
            # Weighted average by confidence
            total_w = sum(max(v.confidence, 0.01) for v in votes) or 1.0
            chosen = sum(float(v.value) * max(v.confidence, 0.01) for v in votes) / total_w
    else:
        # Majority for enums / bools; for toxicity prefer True (conservative)
        if safety_field and any(bool(v) for v in values):
            chosen = True
            conflict = not all(bool(v) == bool(values[0]) for v in values)
        else:
            counts: dict[str, float] = {}
            for vote in votes:
                key = json.dumps(vote.value, sort_keys=True, default=str)
                counts[key] = counts.get(key, 0.0) + max(vote.confidence, 0.01)
            best_key = max(counts, key=counts.get)
            chosen = json.loads(best_key)
            conflict = len(counts) > 1

    sources: list[SourceRef] = []
    for vote in votes:
        sources.extend(vote.sources)
    confidence = sum(v.confidence for v in votes) / len(votes)
    if conflict:
        confidence *= 0.7
    return FieldValue(
        value=chosen,
        raw_value=[v.raw_value for v in votes],
        confidence=round(min(confidence, 1.0), 3),
        conflict=conflict,
        sources=sources,
        last_verified=date.today().isoformat() if not conflict else None,
        unit=votes[0].unit,
    )


@lru_cache(maxsize=1)
def load_seed_plants() -> list[dict[str, Any]]:
    if not SEED_PATH.exists():
        return []
    payload = json.loads(SEED_PATH.read_text())
    return list(payload.get("plants", []))


def canonical_index() -> dict[str, CanonicalPlant]:
    return {p["id"]: provenanced_from_seed_plant(p) for p in load_seed_plants() if p.get("id")}
