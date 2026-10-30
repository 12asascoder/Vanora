from __future__ import annotations

import re
from typing import Any

WATER_STYLE_HINTS = (
    (
        "when_fully_dry",
        ("allow to dry completely", "dry out fully", "let soil dry"),
    ),
    ("keep_evenly_moist", ("evenly moist", "keep moist", "do not let dry")),
    (
        "when_top_soil_dry",
        ("top inch", "top 2 inch", "when the top", "surface dry"),
    ),
)

LIGHT_HINTS = (
    ("direct_sun", ("full sun", "direct sun", "direct sunlight")),
    ("bright_indirect", ("bright indirect", "filtered sun", "bright filtered", "east-facing")),
    ("medium", ("medium light", "partial shade", "part sun", "part shade")),
    ("low", ("low light", "low-light", "full shade", "deep shade")),
)

WEEK = re.compile(
    r"(?:every|water(?:ing)?(?: every)?)\s*(\d+)(?:\s*(?:to|-)\s*(\d+))?\s*week",
    re.I,
)
DAY = re.compile(
    r"(?:every|water(?:ing)?(?: every)?)\s*(\d+)(?:\s*(?:to|-)\s*(\d+))?\s*day",
    re.I,
)
TEMP = re.compile(r"(\d{1,2})\s*(?:-|to)\s*(\d{1,2})\s*°?\s*c", re.I)


def parse_water_interval(text: str) -> tuple[int, int] | None:
    week = WEEK.search(text)
    if week:
        low = int(week.group(1)) * 7
        high = int(week.group(2) or week.group(1)) * 7
        return min(low, high), max(low, high)
    day = DAY.search(text)
    if day:
        low = int(day.group(1))
        high = int(day.group(2) or day.group(1))
        return min(low, high), max(low, high)
    return None


def parse_water_style(text: str) -> str | None:
    lowered = text.lower()
    for style, hints in WATER_STYLE_HINTS:
        if any(hint in lowered for hint in hints):
            return style
    return None


def parse_light_need(text: str) -> str | None:
    lowered = text.lower()
    for need, hints in LIGHT_HINTS:
        if any(hint in lowered for hint in hints):
            return need
    return None


def parse_temp_c(text: str) -> tuple[float, float] | None:
    match = TEMP.search(text)
    if not match:
        return None
    low = float(match.group(1))
    high = float(match.group(2))
    return min(low, high), max(low, high)


def facts_from_text(
    text: str,
    source_name: str,
    source_url: str,
    confidence: float,
) -> dict[str, Any]:
    interval = parse_water_interval(text)
    temps = parse_temp_c(text)
    facts: dict[str, Any] = {
        "source_name": source_name,
        "source_url": source_url,
        "confidence": confidence,
    }
    style = parse_water_style(text)
    if style:
        facts["water_style"] = style
    if interval:
        facts["water_interval_min_days"] = interval[0]
        facts["water_interval_max_days"] = interval[1]
    light = parse_light_need(text)
    if light:
        facts["light_need"] = light
    if temps:
        facts["min_temp_c"] = temps[0]
        facts["max_temp_c"] = temps[1]
    return facts
