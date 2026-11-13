from __future__ import annotations

import json
from dataclasses import dataclass, field
from functools import lru_cache
from pathlib import Path
from typing import Any


DATA_PATH = Path(__file__).resolve().parents[3] / "data" / "recommendation_seed.json"


@dataclass(frozen=True)
class RecommendationProfile:
    goals: set[str] = field(default_factory=set)
    spaces: set[str] = field(default_factory=set)
    sun_hours: float = 4.5
    climate_zone: str = "tropical"
    has_pets: bool = False
    prefers_easy: bool = False
    max_size_cm: float | None = None
    limit: int = 5


@dataclass(frozen=True)
class RankedPlant:
    plant: dict[str, Any]
    score: float
    reason: str
    relaxed: bool
    confidence: float = 0.55
    warnings: tuple[str, ...] = ()
    sources: tuple[str, ...] = ("plantpot-seed",)


class RecommendationEngine:
    def __init__(self, seed: dict[str, Any] | None = None) -> None:
        payload = seed or load_seed()
        self.weights = payload.get("weights", {})
        self.plants: list[dict[str, Any]] = list(payload.get("plants", []))
        try:
            from app.domain.plants import load_config

            rec = load_config().get("recommend", {})
            for key in ("purpose", "light", "space", "climate", "difficulty"):
                if key in rec:
                    self.weights[key] = rec[key]
            self.seed_cap = float(rec.get("seed_confidence_cap", 0.55))
        except Exception:
            self.seed_cap = 0.55

    def get_recommendations(self, profile: RecommendationProfile) -> list[RankedPlant]:
        if not self.plants:
            return []
        strict = self._rank(self._filter(self.plants, profile, strict=True), profile, relaxed=False)
        if strict:
            return self._diversify(strict)[: profile.limit]
        relaxed = self._rank(self._filter(self.plants, profile, strict=False), profile, relaxed=True)
        return self._diversify(relaxed)[: profile.limit]

    def _filter(
        self, plants: list[dict[str, Any]], profile: RecommendationProfile, *, strict: bool
    ) -> list[dict[str, Any]]:
        out: list[dict[str, Any]] = []
        for plant in plants:
            # Hard safety filter — never recommend toxic plants when pets=true.
            if profile.has_pets and plant.get("toxicToPets"):
                continue
            invasive = plant.get("invasiveRegions") or plant.get("invasive_regions") or []
            if profile.climate_zone and profile.climate_zone in set(invasive):
                continue
            if profile.max_size_cm is not None and float(plant.get("matureSizeCm", 0)) > profile.max_size_cm:
                continue
            if strict:
                light_min = float(plant.get("lightMinHours", 0))
                light_max = float(plant.get("lightMaxHours", 24))
                if profile.sun_hours < light_min - 0.5:
                    continue
                if profile.sun_hours > light_max + 2:
                    continue
                if profile.spaces and set(profile.spaces).isdisjoint(set(plant.get("spaces", []))):
                    continue
            out.append(plant)
        return out

    def _rank(
        self, plants: list[dict[str, Any]], profile: RecommendationProfile, *, relaxed: bool
    ) -> list[RankedPlant]:
        ranked: list[RankedPlant] = []
        for plant in plants:
            purpose = self._purpose_score(plant, profile.goals)
            light = self._light_score(plant, profile.sun_hours)
            space = self._space_score(plant, profile.spaces)
            climate = 1.0 if profile.climate_zone in plant.get("climateZones", []) else 0.35
            difficulty = self._difficulty_score(plant, profile.prefers_easy)
            total = (
                purpose * float(self.weights.get("purpose", 0.35))
                + light * float(self.weights.get("light", 0.25))
                + space * float(self.weights.get("space", 0.2))
                + climate * float(self.weights.get("climate", 0.1))
                + difficulty * float(self.weights.get("difficulty", 0.1))
            )
            warnings: list[str] = []
            if plant.get("toxicToPets"):
                warnings.append("Toxic to pets if ingested.")
            if "air" in (plant.get("purposes") or {}) and float((plant.get("purposes") or {}).get("air", 0)) > 0.4:
                warnings.append(
                    "Air-quality benefit is modest; houseplants do not replace ventilation."
                )
            confidence = min(self.seed_cap, 0.35 + total * 0.35)
            if relaxed:
                confidence *= 0.85
                warnings.append("Relaxed match — confirm light and space fit.")
            ranked.append(
                RankedPlant(
                    plant=plant,
                    score=round(total, 2),
                    reason=self._reason(plant, profile, purpose, light),
                    relaxed=relaxed,
                    confidence=round(confidence, 3),
                    warnings=tuple(warnings),
                    sources=("plantpot-seed",),
                )
            )
        ranked.sort(key=lambda item: (-item.score, item.plant.get("commonName", "")))
        return ranked

    @staticmethod
    def _diversify(ranked: list[RankedPlant]) -> list[RankedPlant]:
        seen: set[str] = set()
        unique: list[RankedPlant] = []
        rest: list[RankedPlant] = []
        for item in ranked:
            family = str(item.plant.get("botanicalName", item.plant.get("id", ""))).split(" ")[0]
            if family not in seen:
                seen.add(family)
                unique.append(item)
            else:
                rest.append(item)
        return unique + rest

    @staticmethod
    def _purpose_score(plant: dict[str, Any], goals: set[str]) -> float:
        if not goals:
            return 0.5
        purposes = plant.get("purposes", {})
        scores = [float(purposes[g]) for g in goals if g in purposes]
        if not scores:
            return 0.15
        return sum(scores) / len(scores)

    @staticmethod
    def _light_score(plant: dict[str, Any], hours: float) -> float:
        light_min = float(plant.get("lightMinHours", 0))
        light_max = float(plant.get("lightMaxHours", 24))
        if hours < light_min:
            return max(0.0, 1 - (light_min - hours) / 4)
        if hours > light_max:
            return max(0.0, 1 - (hours - light_max) / 4)
        return 1.0

    @staticmethod
    def _space_score(plant: dict[str, Any], spaces: set[str]) -> float:
        if not spaces:
            return 0.5
        return 1.0 if not spaces.isdisjoint(set(plant.get("spaces", []))) else 0.2

    @staticmethod
    def _difficulty_score(plant: dict[str, Any], prefers_easy: bool) -> float:
        easy = plant.get("difficulty") in {"easy", "easiest"}
        if prefers_easy:
            return 1.0 if easy else 0.35
        return 0.7

    @staticmethod
    def _reason(plant: dict[str, Any], profile: RecommendationProfile, purpose: float, light: float) -> str:
        parts: list[str] = []
        if light >= 0.85:
            parts.append("Thrives in low light" if profile.sun_hours < 3 else "Matches your sun hours")
        purposes = plant.get("purposes", {})
        if profile.goals:
            best = max(profile.goals, key=lambda g: float(purposes.get(g, 0.0)))
            if float(purposes.get(best, 0.0)) >= 0.7:
                parts.append(f"great for {best}")
        if not parts:
            return str(plant.get("careSummary", "A solid match for your garden."))
        return " and ".join(parts) + "."


@lru_cache(maxsize=1)
def load_seed() -> dict[str, Any]:
    with DATA_PATH.open(encoding="utf-8") as handle:
        return json.load(handle)
