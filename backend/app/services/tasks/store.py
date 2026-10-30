from __future__ import annotations

from copy import deepcopy
from datetime import UTC, date, datetime
from threading import Lock
from typing import Any
from uuid import uuid4

from app.config import settings


def _now() -> datetime:
    return datetime.now(UTC)


def _new_id() -> str:
    return str(uuid4())


def _as_date(value: Any) -> date | None:
    if value is None:
        return None
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    text = str(value)[:10]
    return date.fromisoformat(text)


class MemoryTaskStore:
    def __init__(self) -> None:
        self._lock = Lock()
        self.species: dict[str, dict[str, Any]] = {}
        self.spaces: dict[str, dict[str, Any]] = {}
        self.plants: dict[str, dict[str, Any]] = {}
        self.tasks: dict[str, dict[str, Any]] = {}
        self.logs: list[dict[str, Any]] = []
        self.streaks: dict[str, dict[str, Any]] = {}
        self.streak_days: dict[tuple[str, date], bool] = {}
        self.weather: dict[str, dict[str, Any]] = {}

    def upsert_species(self, row: dict[str, Any]) -> dict[str, Any]:
        species_id = str(row["species_id"])
        existing = self.species.get(species_id)
        if existing and existing.get("is_manual_override"):
            return deepcopy(existing)
        self.species[species_id] = {**existing, **row} if existing else dict(row)
        return deepcopy(self.species[species_id])

    def get_species(self, species_id: str | None) -> dict[str, Any] | None:
        if not species_id:
            return None
        row = self.species.get(species_id)
        return deepcopy(row) if row else None

    def find_species(self, name: str, scientific: str) -> dict[str, Any] | None:
        needle = scientific.strip().lower() or name.strip().lower()
        for row in self.species.values():
            if row["scientific_name"].lower() == needle:
                return deepcopy(row)
            if row["common_name"].lower() == name.strip().lower():
                return deepcopy(row)
        return None

    def list_species(self) -> list[dict[str, Any]]:
        return [deepcopy(row) for row in self.species.values()]

    def upsert_space(self, user_id: str, payload: dict[str, Any]) -> dict[str, Any]:
        space_id = payload.get("id") or _new_id()
        for row in self.spaces.values():
            if row["user_id"] == user_id and row["name"].lower() == payload["name"].lower():
                row.update({k: v for k, v in payload.items() if v is not None})
                row["id"] = row["id"]
                return deepcopy(row)
        row = {
            "id": space_id,
            "user_id": user_id,
            "name": payload["name"],
            "light_level": payload.get("light_level"),
            "has_direct_sun": bool(payload.get("has_direct_sun")),
            "is_outdoor": bool(payload.get("is_outdoor")),
            "latitude": payload.get("latitude"),
            "longitude": payload.get("longitude"),
        }
        self.spaces[space_id] = row
        return deepcopy(row)

    def get_space(self, space_id: str | None) -> dict[str, Any] | None:
        if not space_id:
            return None
        row = self.spaces.get(space_id)
        return deepcopy(row) if row else None

    def list_spaces(self, user_id: str) -> list[dict[str, Any]]:
        return [deepcopy(row) for row in self.spaces.values() if row["user_id"] == user_id]

    def upsert_plant(self, user_id: str, payload: dict[str, Any]) -> dict[str, Any]:
        plant_id = str(payload["id"])
        existing = self.plants.get(plant_id)
        row = dict(existing or {})
        row.update(payload)
        row["id"] = plant_id
        row["user_id"] = user_id
        if existing is None:
            row["created_at"] = payload.get("created_at") or _now()
        self.plants[plant_id] = row
        return deepcopy(row)

    def get_plant(self, plant_id: str) -> dict[str, Any] | None:
        row = self.plants.get(plant_id)
        return deepcopy(row) if row else None

    def list_plants(self, user_id: str) -> list[dict[str, Any]]:
        return [deepcopy(row) for row in self.plants.values() if row["user_id"] == user_id]

    def pending_task(self, plant_id: str, task_type: str) -> dict[str, Any] | None:
        return self.typed_task(plant_id, task_type, ("pending",))

    def typed_task(
        self,
        plant_id: str,
        task_type: str,
        statuses: tuple[str, ...],
    ) -> dict[str, Any] | None:
        for row in self.tasks.values():
            if row["user_plant_id"] != plant_id:
                continue
            if row["type"] != task_type:
                continue
            if row["status"] in statuses:
                return deepcopy(row)
        return None

    def insert_task(self, payload: dict[str, Any]) -> dict[str, Any]:
        row = dict(payload)
        row["id"] = payload.get("id") or _new_id()
        self.tasks[row["id"]] = row
        return deepcopy(row)

    def get_task(self, task_id: str) -> dict[str, Any] | None:
        row = self.tasks.get(task_id)
        return deepcopy(row) if row else None

    def update_task(self, task_id: str, fields: dict[str, Any]) -> dict[str, Any] | None:
        row = self.tasks.get(task_id)
        if row is None:
            return None
        row.update(fields)
        return deepcopy(row)

    def list_tasks(self, user_id: str, day: date | None = None) -> list[dict[str, Any]]:
        rows: list[dict[str, Any]] = []
        for row in self.tasks.values():
            if row["user_id"] != user_id:
                continue
            if day is not None and _as_date(row.get("due_date")) != day:
                if row.get("status") == "snoozed":
                    until = _as_date(row.get("snoozed_until"))
                    if until is None or until > day:
                        continue
                elif _as_date(row.get("due_date")) is not None:
                    due = _as_date(row["due_date"])
                    if due is None or due > day:
                        continue
                    if row.get("status") != "pending":
                        continue
            rows.append(deepcopy(row))
        return rows

    def has_care_today(self, user_id: str, today: date) -> bool:
        plant_ids = {str(row["id"]) for row in self.list_plants(user_id)}
        counted = {"water", "move", "fertilise", "rotate"}
        for row in self.logs:
            if str(row.get("user_plant_id")) not in plant_ids:
                continue
            if row.get("action") not in counted:
                continue
            if _as_date(row.get("created_at")) == today:
                return True
        for row in self.tasks.values():
            if row.get("user_id") != user_id:
                continue
            if row.get("status") != "done":
                continue
            if row.get("type") not in counted:
                continue
            if _as_date(row.get("completed_at")) == today:
                return True
        return False

    def add_log(self, plant_id: str, action: str, note: str | None) -> dict[str, Any]:
        row = {
            "id": _new_id(),
            "user_plant_id": plant_id,
            "action": action,
            "created_at": _now(),
            "note": note,
        }
        self.logs.append(row)
        return deepcopy(row)

    def list_logs(self, plant_id: str) -> list[dict[str, Any]]:
        return [deepcopy(row) for row in self.logs if row["user_plant_id"] == plant_id]

    def get_streak(self, user_id: str) -> dict[str, Any]:
        row = self.streaks.get(user_id)
        if row:
            return deepcopy(row)
        return {
            "user_id": user_id,
            "current_streak": 0,
            "longest_streak": 0,
            "last_completed_date": None,
        }

    def save_streak(self, user_id: str, row: dict[str, Any]) -> dict[str, Any]:
        stored = {"user_id": user_id, **row}
        self.streaks[user_id] = stored
        return deepcopy(stored)

    def mark_streak_day(self, user_id: str, day: date, complete: bool) -> None:
        self.streak_days[(user_id, day)] = complete

    def completed_days(self, user_id: str) -> set[date]:
        return {day for (uid, day), ok in self.streak_days.items() if uid == user_id and ok}

    def save_weather(self, row: dict[str, Any]) -> dict[str, Any]:
        key = str(row.get("space_id") or row["user_id"])
        self.weather[key] = dict(row)
        return deepcopy(row)

    def get_weather(self, user_id: str, space_id: str | None) -> dict[str, Any] | None:
        key = str(space_id or user_id)
        row = self.weather.get(key)
        return deepcopy(row) if row else None


class TaskStore:
    def __init__(self, memory: MemoryTaskStore) -> None:
        self.memory = memory

    def __getattr__(self, name: str):
        return getattr(self.memory, name)


store = TaskStore(MemoryTaskStore())


def reset_store() -> None:
    store.memory = MemoryTaskStore()


def supabase_ready() -> bool:
    url = settings.supabase_url
    return "YOUR_PROJECT" not in url and bool(settings.supabase_service_role_key)
