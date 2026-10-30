from __future__ import annotations

from datetime import UTC, date, datetime
from typing import Any

from app.schemas.tasks import PlantToday, SpaceOut, TaskOut, TodayResponse
from app.services.tasks import move as move_rule
from app.services.tasks import streak as streak_rule
from app.services.tasks import water as water_rule
from app.services.tasks.store import store

PRIORITY = {"water": 0, "move": 1, "fertilise": 2, "rotate": 3}
BUTTON = {
    "water": ("Water", "drop.fill"),
    "move": ("Move", "paperplane.fill"),
    "fertilise": ("Feed", "leaf.fill"),
    "rotate": ("Rotate", "arrow.triangle.2.circlepath"),
}


def _display_name(plant: dict[str, Any], species: dict[str, Any]) -> str:
    generic = {"", "plant", "plants", "this plant", "houseplant", "unknown"}
    nickname = str(plant.get("nickname") or "").strip()
    common = str(species.get("common_name") or "").strip()
    scientific = str(species.get("scientific_name") or "").strip()
    for candidate in (nickname, common, scientific):
        if candidate.lower() not in generic:
            return candidate
    return "New buddy"


def _as_date(value: Any) -> date | None:
    if value is None:
        return None
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    return date.fromisoformat(str(value)[:10])


def open_tasks(user_id: str, today: date) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for row in store.list_tasks(user_id):
        status = row.get("status")
        due = _as_date(row.get("due_date"))
        if status == "pending" and due is not None and due <= today:
            rows.append(row)
        elif status == "snoozed":
            until = _as_date(row.get("snoozed_until")) or due
            if until is not None and until <= today:
                rows.append(row)
    rows.sort(key=lambda item: PRIORITY.get(item["type"], 9))
    return rows


def to_task_out(row: dict[str, Any], water_style: str) -> TaskOut:
    due = _as_date(row["due_date"]) or date.today()
    soil = row["type"] == "water" and water_rule.needs_soil_check(water_style)
    return TaskOut(
        id=str(row["id"]),
        plant_id=str(row["user_plant_id"]),
        type=row["type"],
        status=row["status"],
        due_date=due,
        reason_code=row.get("reason_code"),
        reason_text=row.get("reason_text"),
        suggested_space_id=row.get("suggested_space_id"),
        needs_soil_check=soil,
        snoozed_until=_as_date(row.get("snoozed_until")),
    )


def status_line(task: dict[str, Any] | None, next_days: int | None) -> str:
    if task is None:
        if next_days is None:
            return "Settled today"
        if next_days <= 0:
            return "Needs water today"
        if next_days == 1:
            return "Next water in 1 day"
        return f"Next water in {next_days} days"
    if task["type"] == "water":
        return "Needs water today"
    if task["type"] == "move":
        return (
            task.get("reason_text")
            or move_rule.reason_text(task.get("reason_code"))
            or "Move needed"
        )
    if task["type"] == "fertilise":
        return "Feed due today"
    return "Give it a quarter turn"


def summary_for(plants: list[PlantToday]) -> str:
    busy = [row for row in plants if row.top_task is not None]
    if not busy:
        return "All done, your garden is happy"
    parts: list[str] = []
    for index, row in enumerate(busy):
        name = row.name
        kind = row.top_task.type if row.top_task else "water"
        if kind == "water":
            phrase = f"{name} is feeling thirsty"
        elif kind == "move":
            phrase = f"your {name} misses the gentle sun"
        elif kind == "fertilise":
            phrase = f"{name} is ready for a light feed"
        else:
            phrase = f"{name} wants a turn toward the light"
        if index == 0:
            parts.append(phrase)
        else:
            parts.append(f"and {phrase}")
    text = ", ".join(parts)
    if not text.endswith("."):
        text += "."
    return text[0].upper() + text[1:]


def build_today(user_id: str, opened_app: bool = True) -> TodayResponse:
    today = date.today()
    plants = store.list_plants(user_id)
    spaces = store.list_spaces(user_id)
    tasks = open_tasks(user_id, today)
    by_plant: dict[str, list[dict[str, Any]]] = {}
    for task in tasks:
        by_plant.setdefault(str(task["user_plant_id"]), []).append(task)
    space_map = {str(row["id"]): row for row in spaces}
    cards: list[PlantToday] = []
    for plant in plants:
        species = store.get_species(plant.get("species_id")) or {}
        water_style = species.get("water_style", "when_top_soil_dry")
        plant_tasks = by_plant.get(str(plant["id"]), [])
        top = plant_tasks[0] if plant_tasks else None
        others = plant_tasks[1:]
        space = space_map.get(str(plant.get("space_id") or ""))
        next_at = _as_date(plant.get("next_water_at"))
        next_days = (next_at - today).days if next_at else None
        button = BUTTON.get(top["type"]) if top else None
        needs_light = space is not None and space.get("light_level") is None
        cards.append(
            PlantToday(
                plant_id=str(plant["id"]),
                name=_display_name(plant, species),
                space_id=str(plant["space_id"]) if plant.get("space_id") else None,
                space_name=(space or {}).get("name") or "Home",
                top_task=to_task_out(top, water_style) if top else None,
                other_tasks=[to_task_out(item, water_style) for item in others],
                status_line=status_line(top, next_days),
                button_title=button[0] if button else None,
                button_symbol=button[1] if button else None,
                needs_soil_check=bool(
                    top and top["type"] == "water" and water_rule.needs_soil_check(water_style)
                ),
                needs_light_info=needs_light,
                next_water_in_days=next_days,
            )
        )
    visible = [row for row in cards if row.top_task is not None]
    pending_left = len(visible)
    streak_row = store.get_streak(user_id)
    completed = store.completed_days(user_id)
    applied = streak_rule.apply_open_day(
        streak_row,
        completed,
        today,
        pending_left,
        opened_app,
        logged_care=store.has_care_today(user_id, today),
    )
    store.save_streak(user_id, applied)
    if applied["last_completed_date"] == today:
        store.mark_streak_day(user_id, today, True)
        completed.add(today)
    week = streak_rule.week_flags(completed, today)
    space_out = [
        SpaceOut(
            id=str(row["id"]),
            name=row["name"],
            light_level=row.get("light_level"),
            has_direct_sun=bool(row.get("has_direct_sun")),
            is_outdoor=bool(row.get("is_outdoor")),
        )
        for row in spaces
    ]
    return TodayResponse(
        tasks_left=pending_left,
        summary_text=summary_for(cards),
        current_streak=int(applied["current_streak"]),
        longest_streak=int(applied["longest_streak"]),
        week=week,
        plants=cards,
        spaces=space_out,
        generated_at=datetime.now(UTC),
    )
