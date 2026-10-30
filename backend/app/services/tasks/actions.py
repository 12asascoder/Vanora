from __future__ import annotations

from datetime import UTC, date, datetime, timedelta

from fastapi import HTTPException

from app.schemas.tasks import GenerateRequest
from app.services.tasks import water as water_rule
from app.services.tasks.generate import generate
from app.services.tasks.store import store
from app.services.tasks.today import build_today


def _owned_task(task_id: str, user_id: str) -> dict:
    row = store.get_task(task_id)
    if row is None or row.get("user_id") != user_id:
        raise HTTPException(status_code=404, detail="That task is no longer available.")
    return row


async def complete_task(task_id: str, user_id: str):
    row = _owned_task(task_id, user_id)
    plant = store.get_plant(row["user_plant_id"])
    if plant is None:
        raise HTTPException(status_code=404, detail="That plant is no longer in your garden.")
    now = datetime.now(UTC)
    store.update_task(
        task_id,
        {"status": "done", "completed_at": now},
    )
    note = None
    if row["type"] == "water":
        next_at = plant.get("next_water_at")
        scheduled = next_at if hasattr(next_at, "year") else date.today()
        if isinstance(scheduled, datetime):
            scheduled = scheduled.date()
        note = water_rule.water_timing_note(now, scheduled)
        store.upsert_plant(
            user_id,
            {**plant, "last_watered_at": now},
        )
    store.add_log(plant["id"], row["type"], note)
    await generate(user_id, GenerateRequest(opened_app=True))
    return build_today(user_id, opened_app=True)


async def snooze_task(task_id: str, user_id: str, days: int):
    row = _owned_task(task_id, user_id)
    until = date.today() + timedelta(days=days)
    store.update_task(
        task_id,
        {
            "status": "snoozed",
            "snoozed_until": until,
            "due_date": until,
        },
    )
    store.add_log(row["user_plant_id"], "snooze", f"{days}d")
    await generate(user_id, GenerateRequest(opened_app=True))
    return build_today(user_id, opened_app=True)


async def move_plant(plant_id: str, user_id: str, space_id: str):
    plant = store.get_plant(plant_id)
    if plant is None or plant.get("user_id") != user_id:
        raise HTTPException(status_code=404, detail="That plant is no longer in your garden.")
    space = store.get_space(space_id)
    if space is None or space.get("user_id") != user_id:
        raise HTTPException(status_code=404, detail="Choose one of your saved spaces.")
    store.upsert_plant(user_id, {**plant, "space_id": space_id})
    pending = store.pending_task(plant_id, "move")
    if pending:
        store.update_task(
            pending["id"],
            {"status": "done", "completed_at": datetime.now(UTC)},
        )
    store.add_log(plant_id, "move", space.get("name"))
    await generate(user_id, GenerateRequest(opened_app=True))
    return build_today(user_id, opened_app=True)


async def set_space_light(space_id: str, user_id: str, light_level: str, has_direct_sun: bool):
    space = store.get_space(space_id)
    if space is None or space.get("user_id") != user_id:
        raise HTTPException(status_code=404, detail="Choose one of your saved spaces.")
    store.upsert_space(
        user_id,
        {
            **space,
            "light_level": light_level,
            "has_direct_sun": has_direct_sun,
        },
    )
    await generate(user_id, GenerateRequest(opened_app=True))
    return build_today(user_id, opened_app=True)
