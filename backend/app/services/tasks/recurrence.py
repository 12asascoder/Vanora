from __future__ import annotations

from dataclasses import dataclass
from datetime import date, datetime, timedelta, timezone
from zoneinfo import ZoneInfo


TASK_TYPES = (
    "watering",
    "fertilising",
    "pruning",
    "repotting",
    "rotating",
    "misting",
    "pest_check",
    "seasonal",
)


@dataclass(frozen=True)
class TaskOccurrence:
    task_type: str
    plant_id: str
    due_date: date
    source: str  # "suggestion" | "user_override"
    interval_days: int


def next_occurrence(
    *,
    last_completed: date | None,
    interval_days: int,
    today: date | None = None,
    snooze_days: int = 0,
    skip: bool = False,
) -> date:
    """Compute next due date; skip advances one full interval, snooze adds days."""
    base = today or date.today()
    start = last_completed or base
    days = max(1, int(interval_days))
    nxt = start + timedelta(days=days)
    if skip:
        nxt = max(nxt, base) + timedelta(days=days)
    if snooze_days:
        nxt = max(nxt, base) + timedelta(days=max(0, snooze_days))
    if nxt < base:
        nxt = base
    return nxt


def shift_for_rain(*, due: date, rain_mm: float | None, threshold_mm: float = 5.0) -> date:
    if rain_mm is not None and rain_mm >= threshold_mm:
        return due + timedelta(days=1)
    return due


def in_quiet_hours(
    when: datetime,
    *,
    quiet_start_hour: int = 21,
    quiet_end_hour: int = 7,
    tz_name: str = "UTC",
) -> bool:
    local = when.astimezone(ZoneInfo(tz_name))
    hour = local.hour
    if quiet_start_hour > quiet_end_hour:
        return hour >= quiet_start_hour or hour < quiet_end_hour
    return quiet_start_hour <= hour < quiet_end_hour


def schedule_notification_time(
    due: date,
    *,
    hour: int = 8,
    tz_name: str = "UTC",
    quiet_start_hour: int = 21,
    quiet_end_hour: int = 7,
) -> datetime:
    """Pick a local send time, bouncing out of quiet hours to quiet_end."""
    tz = ZoneInfo(tz_name)
    candidate = datetime(due.year, due.month, due.day, hour, 0, tzinfo=tz)
    if in_quiet_hours(
        candidate,
        quiet_start_hour=quiet_start_hour,
        quiet_end_hour=quiet_end_hour,
        tz_name=tz_name,
    ):
        candidate = datetime(due.year, due.month, due.day, quiet_end_hour, 0, tzinfo=tz)
        if candidate.hour < quiet_end_hour:
            candidate += timedelta(days=1)
            candidate = candidate.replace(hour=quiet_end_hour)
    return candidate.astimezone(timezone.utc)


def dedupe_tasks(tasks: list[TaskOccurrence]) -> list[TaskOccurrence]:
    seen: set[tuple[str, str, str]] = set()
    out: list[TaskOccurrence] = []
    for task in tasks:
        key = (task.task_type, task.plant_id, task.due_date.isoformat())
        if key in seen:
            continue
        seen.add(key)
        out.append(task)
    return out


def dst_safe_local_date(instant: datetime, tz_name: str) -> date:
    """Convert an instant to a civil date in tz, resilient to DST gaps/folds."""
    return instant.astimezone(ZoneInfo(tz_name)).date()
