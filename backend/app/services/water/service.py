from __future__ import annotations

from dataclasses import dataclass, field
from datetime import date, datetime, timezone
from typing import Any

import httpx

from app.domain.plants import canonical_index, load_config
from app.services.tasks import water as water_math
from app.services.tasks.weather import OPEN_METEO, parse_open_meteo, summarise


def _sync_forecast(latitude: float, longitude: float) -> list[dict[str, Any]]:
    params = {
        "latitude": latitude,
        "longitude": longitude,
        "daily": (
            "temperature_2m_max,temperature_2m_min,"
            "relative_humidity_2m_mean,precipitation_sum"
        ),
        "forecast_days": 7,
        "timezone": "auto",
    }
    with httpx.Client(timeout=8.0) as client:
        response = client.get(OPEN_METEO, params=params)
        response.raise_for_status()
        return parse_open_meteo(response.json())


@dataclass
class WateringRecommendation:
    amount_ml: int
    interval_days: float
    next_watering_date: str
    confidence: float
    why: list[str] = field(default_factory=list)
    sources: list[str] = field(default_factory=list)
    skip_for_rain: bool = False
    overwater_risk: str = "low"
    underwater_risk: str = "low"
    finger_test: bool = True
    abstain: bool = False


class WateringService:
    def recommend(
        self,
        *,
        plant_id: str | None = None,
        water_needs: str = "medium",
        pot_size: str = "medium",
        pot_material: str = "terracotta",
        plant_size: str = "medium",
        is_outdoor: bool = False,
        light_level: str | None = "bright_indirect",
        latitude: float | None = None,
        longitude: float | None = None,
        last_watered_at: datetime | None = None,
        logs: list[dict[str, Any]] | None = None,
        growth_stage: str = "established",
    ) -> WateringRecommendation:
        cfg = load_config().get("watering", {})
        why: list[str] = []
        sources: list[str] = ["plantpot-seed", "open-meteo"]
        confidence = 0.55

        plant = canonical_index().get(plant_id or "")
        if plant and plant.water_interval_days:
            interval_hint = float(plant.water_interval_days.value or 5)
            confidence = min(confidence, float(plant.water_interval_days.confidence or 0.45) + 0.1)
            why.append(f"Species baseline interval ≈ {interval_hint:.0f} days ({water_needs} water needs).")
            min_days = max(1.0, interval_hint * 0.7)
            max_days = interval_hint * 1.4
            if plant.water_needs and plant.water_needs.sources:
                sources.extend(s.source_id for s in plant.water_needs.sources)
        else:
            mapping = {"low": (10.0, 18.0), "medium": (3.0, 7.0), "high": (1.5, 3.5)}
            min_days, max_days = mapping.get(water_needs, (3.0, 7.0))
            why.append(f"Category baseline for {water_needs} water needs.")
            confidence = 0.4

        weather = {"avg_temp_c": None, "avg_humidity": None, "rain_mm": None}
        if latitude is not None and longitude is not None:
            try:
                days = _sync_forecast(latitude, longitude)
                weather = summarise(days)
                why.append("Adjusted using local Open-Meteo forecast.")
            except Exception:
                why.append("Weather unavailable — using seasonal defaults only.")
                confidence *= 0.9
                sources = [s for s in sources if s != "open-meteo"]

        month = datetime.now(timezone.utc).month
        interval = water_math.adjusted_interval(
            min_days,
            max_days,
            month,
            latitude,
            winter_multiplier=float(cfg.get("cold_interval_factor", 1.15)),
            summer_multiplier=float(cfg.get("heat_interval_factor", 0.85)),
            avg_temp_c=weather.get("avg_temp_c"),  # type: ignore[arg-type]
            avg_humidity=weather.get("avg_humidity"),  # type: ignore[arg-type]
            rain_mm=weather.get("rain_mm"),  # type: ignore[arg-type]
            is_outdoor=is_outdoor,
            light_level=light_level,
            pot_size=pot_size,
            pot_material=pot_material,
            plant_size=plant_size,
            logs=logs or [],
        )

        if growth_stage == "seedling":
            interval *= 0.9
            why.append("Seedling stage: slightly more frequent watering.")
        elif growth_stage == "dormant":
            interval *= 1.25
            why.append("Dormant season: stretch the interval.")

        rain_skip = False
        rain_mm = weather.get("rain_mm")
        if is_outdoor and isinstance(rain_mm, (int, float)) and rain_mm >= float(cfg.get("rain_skip_mm", 5)):
            rain_skip = True
            why.append(f"Outdoor rain (~{rain_mm:.0f} mm) — skip or delay watering.")
            interval = max(interval, interval + 1)

        ml_table = cfg.get("baseline_ml_by_size") or {"small": 120, "medium": 250, "large": 450}
        amount = int(ml_table.get(plant_size, 250))
        if pot_size == "small":
            amount = int(amount * 0.7)
        elif pot_size == "large":
            amount = int(amount * 1.3)
        why.append(f"Suggested amount {amount} ml for a {pot_size} {pot_material} pot.")

        # Risk flags
        over = "low"
        under = "low"
        avg_temp = weather.get("avg_temp_c")
        if isinstance(avg_temp, (int, float)) and avg_temp >= float(cfg.get("heat_above_c", 30)) and is_outdoor:
            under = "medium"
            why.append("Heatwave risk: watch for underwatering.")
        if water_needs == "low" and pot_material == "plastic":
            over = "medium"
            why.append("Succulent-like needs in plastic: overwatering risk.")

        # Keep adaptive learning inside safe bounds (already in water_math.learned_factor)
        next_day = water_math.next_water_date(last_watered_at, interval)
        if rain_skip:
            next_day = max(next_day, date.today())

        finger = bool(cfg.get("finger_test_prompt", True))
        if finger:
            why.append("Confirm with a finger test before watering.")

        return WateringRecommendation(
            amount_ml=amount,
            interval_days=round(interval, 2),
            next_watering_date=next_day.isoformat(),
            confidence=round(min(max(confidence, 0.0), 0.85), 3),
            why=why,
            sources=sorted(set(sources)),
            skip_for_rain=rain_skip,
            overwater_risk=over,
            underwater_risk=under,
            finger_test=finger,
            abstain=confidence < 0.3,
        )


def recommend_watering(**kwargs: Any) -> WateringRecommendation:
    return WateringService().recommend(**kwargs)
