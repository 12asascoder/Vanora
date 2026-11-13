from __future__ import annotations

import logging
from typing import Any

from app.config import settings
from app.services.tasks.store import supabase_ready

log = logging.getLogger("plantpot.tasks")
_client = None


def client():
    global _client
    if supabase_ready() is False:
        return None
    if _client is None:
        from supabase import create_client

        _client = create_client(settings.supabase_url, settings.supabase_service_role_key)
    return _client


def _plain(row: dict[str, Any]) -> dict[str, Any]:
    out: dict[str, Any] = {}
    for key, value in row.items():
        if hasattr(value, "isoformat"):
            out[key] = value.isoformat()
        else:
            out[key] = value
    return out


def upsert(table: str, row: dict[str, Any]) -> None:
    db = client()
    if db is None:
        return
    try:
        db.table(table).upsert(_plain(row)).execute()
    except Exception as exc:
        log.warning("supabase %s upsert failed: %s", table, exc)


def persist_user(user_id: str, memory: Any) -> None:
    if client() is None:
        return
    for row in memory.list_species():
        upsert("species_care_profile", row)
    for row in memory.list_spaces(user_id):
        upsert("spaces", row)
    for row in memory.list_plants(user_id):
        upsert("user_plants", row)
    for row in memory.list_tasks(user_id):
        upsert("plant_tasks", row)
    upsert("streaks", memory.get_streak(user_id))
