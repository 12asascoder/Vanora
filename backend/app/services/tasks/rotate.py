from __future__ import annotations

from datetime import date, datetime, timedelta
from typing import Any


def last_rotate_at(logs: list[dict[str, Any]]) -> datetime | None:
    stamps: list[datetime] = []
    for row in logs:
        if row.get("action") != "rotate":
            continue
        created = row.get("created_at")
        if isinstance(created, datetime):
            stamps.append(created)
    if not stamps:
        return None
    return max(stamps)


def should_rotate(
    leans_to_light: bool,
    logs: list[dict[str, Any]],
    today: date,
    created_at: datetime | None,
) -> bool:
    if leans_to_light is False:
        return False
    last = last_rotate_at(logs)
    start = last.date() if last else (created_at.date() if created_at else today)
    due = start + timedelta(days=30)
    if last is None and created_at is None:
        return True
    return due <= today
