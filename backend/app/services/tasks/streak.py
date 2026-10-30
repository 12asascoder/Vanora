from __future__ import annotations

from datetime import date, timedelta
from typing import Any


def monday_of(day: date) -> date:
    return day - timedelta(days=day.weekday())


def week_flags(completed_days: set[date], today: date) -> list[bool]:
    start = monday_of(today)
    flags: list[bool] = []
    for offset in range(7):
        day = start + timedelta(days=offset)
        flags.append(day in completed_days)
    return flags


def counts_today(
    pending_count: int,
    logged_care: bool,
    opened_app: bool,
) -> bool:
    if logged_care:
        return True
    return pending_count == 0 and opened_app


def next_streak(
    current: int,
    last_completed: date | None,
    today: date,
    day_counts: bool,
) -> tuple[int, date | None]:
    if day_counts is False:
        if last_completed is None:
            return 0, last_completed
        missed = (today - last_completed).days
        if missed >= 2:
            return 0, last_completed
        return current, last_completed
    if last_completed == today:
        return max(current, 1), today
    if last_completed is None:
        return 1, today
    gap = (today - last_completed).days
    if gap == 1:
        return current + 1, today
    if gap == 0:
        return max(current, 1), today
    return 1, today


def apply_open_day(
    row: dict[str, Any],
    completed_days: set[date],
    today: date,
    pending_left: int,
    opened_app: bool,
    logged_care: bool = False,
) -> dict[str, Any]:
    current = int(row.get("current_streak") or 0)
    longest = int(row.get("longest_streak") or 0)
    last = row.get("last_completed_date")
    day_counts = counts_today(pending_left, logged_care, opened_app)
    new_current, last_date = next_streak(current, last, today, day_counts)
    if day_counts:
        completed_days.add(today)
    longest = max(longest, new_current)
    return {
        "current_streak": new_current,
        "longest_streak": longest,
        "last_completed_date": last_date,
        "week": week_flags(completed_days, today),
    }
