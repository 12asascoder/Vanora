from __future__ import annotations

from datetime import date, datetime, timedelta
from typing import Any

SOIL_CHECK_STYLES = {"when_top_soil_dry", "when_fully_dry"}


def base_interval(min_days: float, max_days: float) -> float:
    return (float(min_days) + float(max_days)) / 2.0


def season_multiplier(
    month: int,
    latitude: float | None,
    winter: float,
    summer: float,
) -> float:
    southern = latitude is not None and latitude < 0
    local_month = month
    if southern:
        local_month = ((month + 5) % 12) + 1
    if local_month in {12, 1, 2}:
        return float(winter)
    if local_month in {6, 7, 8}:
        return float(summer)
    return (float(winter) + float(summer)) / 2.0


def weather_factor(
    avg_temp_c: float | None,
    avg_humidity: float | None,
    rain_mm: float | None,
    is_outdoor: bool,
) -> float:
    factor = 1.0
    if avg_temp_c is not None:
        if avg_temp_c >= 32:
            factor -= 0.18
        elif avg_temp_c >= 28:
            factor -= 0.10
        elif avg_temp_c <= 16:
            factor += 0.12
    if avg_humidity is not None:
        if avg_humidity >= 75:
            factor += 0.08
        elif avg_humidity <= 40:
            factor -= 0.08
    if rain_mm is not None and rain_mm >= 5:
        factor += 0.12
    factor = max(0.7, min(1.35, factor))
    if is_outdoor:
        return factor
    return 1.0 + 0.3 * (factor - 1.0)


def light_factor(light_level: str | None) -> float:
    if light_level == "direct_sun":
        return 0.80
    if light_level == "bright_indirect":
        return 0.88
    if light_level == "low":
        return 1.20
    return 1.0


def pot_factor(pot_size: str, pot_material: str) -> float:
    value = 1.0
    if pot_size == "small":
        value -= 0.12
    elif pot_size == "large":
        value += 0.12
    if pot_material == "terracotta":
        value -= 0.12
    elif pot_material == "plastic":
        value += 0.06
    return max(0.7, min(1.3, value))


def size_factor(plant_size: str) -> float:
    if plant_size == "large":
        return 0.88
    if plant_size == "small":
        return 1.08
    return 1.0


def learned_factor(
    logs: list[dict[str, Any]],
    scheduled_days: float,
    min_days: float,
    max_days: float,
) -> float:
    if not logs:
        return 1.0
    shifts: list[float] = []
    for row in logs[-12:]:
        action = str(row.get("action", ""))
        if action == "snooze":
            shifts.append(0.08)
        elif action == "water_early":
            shifts.append(-0.08)
        elif action == "water_late":
            shifts.append(0.08)
        elif action == "water":
            note = str(row.get("note") or "")
            if "late" in note:
                shifts.append(0.08)
            elif "early" in note:
                shifts.append(-0.08)
    if not shifts:
        return 1.0
    raw = 1.0 + sum(shifts) / len(shifts)
    low = min_days / max(scheduled_days, 1)
    high = (max_days * 1.5) / max(scheduled_days, 1)
    return max(low, min(high, raw))


def adjusted_interval(
    min_days: float,
    max_days: float,
    month: int,
    latitude: float | None,
    winter_multiplier: float,
    summer_multiplier: float,
    avg_temp_c: float | None,
    avg_humidity: float | None,
    rain_mm: float | None,
    is_outdoor: bool,
    light_level: str | None,
    pot_size: str,
    pot_material: str,
    plant_size: str,
    logs: list[dict[str, Any]],
) -> float:
    base = base_interval(min_days, max_days)
    value = base
    value *= season_multiplier(month, latitude, winter_multiplier, summer_multiplier)
    value *= weather_factor(avg_temp_c, avg_humidity, rain_mm, is_outdoor)
    value *= light_factor(light_level)
    value *= pot_factor(pot_size, pot_material)
    value *= size_factor(plant_size)
    value *= learned_factor(logs, base, min_days, max_days)
    ceiling = max_days * 1.5
    return max(min_days, min(ceiling, value))


def next_water_date(last_watered_at: datetime | None, interval_days: float) -> date:
    if last_watered_at is None:
        return date.today()
    days = max(1, round(interval_days))
    return last_watered_at.date() + timedelta(days=days)


def needs_soil_check(water_style: str) -> bool:
    return water_style in SOIL_CHECK_STYLES


def snooze_days_for(water_style: str) -> int:
    if water_style == "when_fully_dry":
        return 2
    return 1


def water_timing_note(last_watered_at: datetime | None, scheduled: date) -> str:
    if last_watered_at is None:
        return "unknown"
    delta = (last_watered_at.date() - scheduled).days
    if delta <= -2:
        return "late"
    if delta >= 2:
        return "early"
    return "on_time"
