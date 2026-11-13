from __future__ import annotations

from datetime import date, datetime
from zoneinfo import ZoneInfo

from app.services.tasks.recurrence import (
    dedupe_tasks,
    dst_safe_local_date,
    in_quiet_hours,
    next_occurrence,
    schedule_notification_time,
    shift_for_rain,
    TaskOccurrence,
)


def test_next_occurrence_skip_and_snooze():
    due = next_occurrence(last_completed=date(2026, 1, 1), interval_days=7, today=date(2026, 1, 2))
    assert due == date(2026, 1, 8)
    snoozed = next_occurrence(
        last_completed=date(2026, 1, 1),
        interval_days=7,
        today=date(2026, 1, 8),
        snooze_days=2,
    )
    assert snoozed >= date(2026, 1, 10)
    skipped = next_occurrence(
        last_completed=date(2026, 1, 1),
        interval_days=7,
        today=date(2026, 1, 8),
        skip=True,
    )
    assert skipped >= date(2026, 1, 15)


def test_rain_shift_and_dedupe():
    assert shift_for_rain(due=date(2026, 6, 1), rain_mm=12) == date(2026, 6, 2)
    assert shift_for_rain(due=date(2026, 6, 1), rain_mm=1) == date(2026, 6, 1)
    tasks = [
        TaskOccurrence("watering", "a", date(2026, 1, 1), "suggestion", 3),
        TaskOccurrence("watering", "a", date(2026, 1, 1), "suggestion", 3),
        TaskOccurrence("misting", "a", date(2026, 1, 1), "user_override", 2),
    ]
    assert len(dedupe_tasks(tasks)) == 2


def test_quiet_hours_and_dst_date():
    evening = datetime(2026, 1, 1, 22, 0, tzinfo=ZoneInfo("UTC"))
    assert in_quiet_hours(evening, quiet_start_hour=21, quiet_end_hour=7, tz_name="UTC")
    send = schedule_notification_time(date(2026, 1, 1), hour=22, tz_name="UTC")
    assert send.tzinfo is not None
    # US DST spring forward example instant
    instant = datetime(2026, 3, 8, 10, 0, tzinfo=ZoneInfo("UTC"))
    local = dst_safe_local_date(instant, "America/New_York")
    assert local == date(2026, 3, 8)
