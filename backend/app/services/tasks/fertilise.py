from __future__ import annotations

from datetime import date, datetime, timedelta
from typing import Any


def is_growing_season(month: int, latitude: float | None) -> bool:
    southern = latitude is not None and latitude < 0
    local_month = month
    if southern:
        local_month = ((month + 5) % 12) + 1
    return local_month in {3, 4, 5, 6, 7, 8, 9}


def last_fertilise_at(logs: list[dict[str, Any]]) -> datetime | None:
    stamps: list[datetime] = []
    for row in logs:
        if row.get("action") != "fertilise":
            continue
        created = row.get("created_at")
        if isinstance(created, datetime):
            stamps.append(created)
    if not stamps:
        return None
    return max(stamps)


def should_fertilise(
    interval_days: int,
    logs: list[dict[str, Any]],
    today: date,
    month: int,
    latitude: float | None,
) -> bool:
    if interval_days <= 0:
        return False
    if is_growing_season(month, latitude) is False:
        return False
    last = last_fertilise_at(logs)
    if last is None:
        return True
    due = last.date() + timedelta(days=interval_days)
    return due <= today
