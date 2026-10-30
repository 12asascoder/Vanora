from __future__ import annotations

from collections import Counter
from typing import Any

FIELDS = (
    "water_style",
    "water_interval_min_days",
    "water_interval_max_days",
    "light_need",
    "min_temp_c",
    "max_temp_c",
)


def _votes(rows: list[dict[str, Any]], key: str) -> list[Any]:
    return [row[key] for row in rows if key in row and row[key] is not None]


def pick(values: list[Any], conservative: Any | None = None) -> tuple[Any | None, float]:
    if not values:
        return None, 0.0
    counted = Counter(values)
    top, count = counted.most_common(1)[0]
    if count >= 2:
        return top, min(1.0, 0.55 + 0.15 * count)
    if conservative is not None:
        return conservative, 0.4
    return top, 0.45


def merge_facts(rows: list[dict[str, Any]]) -> dict[str, Any]:
    if not rows:
        return {}
    mins = _votes(rows, "water_interval_min_days")
    maxs = _votes(rows, "water_interval_max_days")
    styles = _votes(rows, "water_style")
    lights = _votes(rows, "light_need")
    min_temps = _votes(rows, "min_temp_c")
    max_temps = _votes(rows, "max_temp_c")
    style, style_conf = pick(styles)
    light, light_conf = pick(lights)
    min_days, min_conf = pick(mins, max(mins) if mins else None)
    max_days, max_conf = pick(maxs, max(maxs) if maxs else None)
    low_temp, low_conf = pick(min_temps, max(min_temps) if min_temps else None)
    high_temp, high_conf = pick(max_temps, min(max_temps) if max_temps else None)
    sources = [row.get("source_name") for row in rows if row.get("source_name")]
    urls = [row.get("source_url") for row in rows if row.get("source_url")]
    confidences = [float(row.get("confidence") or 0.4) for row in rows]
    merged: dict[str, Any] = {
        "source_name": ", ".join(dict.fromkeys(sources))[:120],
        "source_url": urls[0] if urls else "",
        "confidence": round(sum(confidences) / len(confidences), 2) if confidences else 0.4,
    }
    if style:
        merged["water_style"] = style
        merged["confidence"] = min(merged["confidence"], style_conf + 0.2)
    if min_days is not None:
        merged["water_interval_min_days"] = int(min_days)
    if max_days is not None:
        merged["water_interval_max_days"] = int(max_days)
    if light:
        merged["light_need"] = light
    if low_temp is not None:
        merged["min_temp_c"] = float(low_temp)
    if high_temp is not None:
        merged["max_temp_c"] = float(high_temp)
    _ = (min_conf, max_conf, light_conf, low_conf, high_conf)
    if len(rows) < 2:
        merged["confidence"] = min(merged["confidence"], 0.5)
    return merged
