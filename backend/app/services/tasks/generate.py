from __future__ import annotations

from datetime import UTC, date, datetime
from typing import Any

from app.schemas.tasks import GenerateRequest, PlantIn, SpaceIn
from app.services.tasks import fertilise as fertilise_rule
from app.services.tasks import move as move_rule
from app.services.tasks import rotate as rotate_rule
from app.services.tasks import water as water_rule
from app.services.tasks import weather as weather_svc
from app.services.tasks.species_seed import match_species, seed_species
from app.services.tasks.store import store
from app.services.tasks.today import build_today


def _outdoor_name(name: str) -> bool:
    lowered = name.lower()
    return any(token in lowered for token in ("balcony", "terrace", "garden", "yard", "outdoor"))


def _ensure_spaces(
    user_id: str,
    spaces: list[SpaceIn],
    plants: list[PlantIn],
    latitude: float | None,
    longitude: float | None,
) -> dict[str, dict[str, Any]]:
    by_name: dict[str, dict[str, Any]] = {}
    incoming = list(spaces)
    seen = {item.name.lower() for item in incoming}
    for plant in plants:
        if plant.space_name.lower() not in seen:
            incoming.append(SpaceIn(name=plant.space_name))
            seen.add(plant.space_name.lower())
    for item in incoming:
        payload = item.model_dump()
        payload["is_outdoor"] = item.is_outdoor or _outdoor_name(item.name)
        payload["latitude"] = item.latitude if item.latitude is not None else latitude
        payload["longitude"] = item.longitude if item.longitude is not None else longitude
        row = store.upsert_space(user_id, payload)
        by_name[row["name"].lower()] = row
    return by_name


async def _weather_for(
    user_id: str,
    space: dict[str, Any] | None,
    latitude: float | None,
    longitude: float | None,
    timezone: str | None,
) -> dict[str, float | None]:
    lat = (space or {}).get("latitude")
    lon = (space or {}).get("longitude")
    if lat is None:
        lat = latitude
    if lon is None:
        lon = longitude
    cached = store.get_weather(user_id, (space or {}).get("id"))
    if cached and cached.get("days"):
        return weather_svc.summarise(cached["days"])
    if lat is None or lon is None:
        return {"avg_temp_c": None, "avg_humidity": None, "rain_mm": None}
    try:
        days = await weather_svc.fetch_forecast(float(lat), float(lon), timezone)
    except Exception:
        return {"avg_temp_c": None, "avg_humidity": None, "rain_mm": None}
    store.save_weather(
        weather_svc.snapshot_row(
            user_id,
            (space or {}).get("id"),
            float(lat),
            float(lon),
            timezone,
            days,
        )
    )
    return weather_svc.summarise(days)


def _as_date(value: Any) -> date | None:
    if value is None:
        return None
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    return date.fromisoformat(str(value)[:10])


def _ensure_task(plant_id: str, user_id: str, task_type: str, fields: dict[str, Any]) -> str | None:
    snoozed = store.typed_task(plant_id, task_type, ("snoozed",))
    if snoozed:
        until = _as_date(snoozed.get("snoozed_until"))
        if until and until > date.today():
            return None
    existing = store.pending_task(plant_id, task_type) or snoozed
    payload = {
        "user_plant_id": plant_id,
        "user_id": user_id,
        "type": task_type,
        "status": "pending",
        "due_date": date.today(),
        **fields,
    }
    if existing:
        store.update_task(existing["id"], payload)
        return "updated"
    store.insert_task(payload)
    return "created"


def _drop_task(plant_id: str, task_type: str) -> None:
    existing = store.pending_task(plant_id, task_type)
    if existing:
        store.update_task(
            existing["id"],
            {"status": "dismissed", "completed_at": datetime.now(UTC)},
        )


def _water_task(
    plant: dict[str, Any],
    species: dict[str, Any],
    space: dict[str, Any] | None,
    weather: dict[str, float | None],
    today: date,
) -> str | None:
    logs = store.list_logs(plant["id"])
    interval = water_rule.adjusted_interval(
        species["water_interval_min_days"],
        species["water_interval_max_days"],
        today.month,
        (space or {}).get("latitude"),
        float(species.get("winter_water_multiplier") or 1.25),
        float(species.get("summer_water_multiplier") or 0.85),
        weather.get("avg_temp_c"),
        weather.get("avg_humidity"),
        weather.get("rain_mm"),
        bool((space or {}).get("is_outdoor")),
        (space or {}).get("light_level"),
        plant.get("pot_size") or "medium",
        plant.get("pot_material") or "plastic",
        plant.get("plant_size") or "medium",
        logs,
    )
    last = plant.get("last_watered_at")
    next_at = water_rule.next_water_date(last, interval)
    store.upsert_plant(
        plant["user_id"],
        {**plant, "next_water_at": next_at, "learned_interval_days": interval},
    )
    if next_at <= today:
        return _ensure_task(plant["id"], plant["user_id"], "water", {"due_date": next_at})
    _drop_task(plant["id"], "water")
    return None


def _move_task(
    plant: dict[str, Any],
    species: dict[str, Any],
    space: dict[str, Any] | None,
    spaces: list[dict[str, Any]],
    weather: dict[str, float | None],
    today: date,
) -> str | None:
    if space is None or space.get("light_level") is None:
        _drop_task(plant["id"], "move")
        return None
    outdoor = bool(space.get("is_outdoor"))
    space_temp = weather.get("avg_temp_c") if outdoor else None
    need = species.get("light_need") or "medium"
    code = move_rule.move_reason(
        need,
        space.get("light_level"),
        bool(space.get("has_direct_sun")),
        species.get("min_temp_c"),
        species.get("max_temp_c"),
        space_temp,
        outdoor,
    )
    if code is None:
        _drop_task(plant["id"], "move")
        return None
    plant_tasks = [
        row
        for row in store.list_tasks(plant["user_id"])
        if str(row.get("user_plant_id")) == str(plant["id"])
    ]
    if move_rule.in_cooldown(store.list_logs(plant["id"]), plant_tasks, today):
        _drop_task(plant["id"], "move")
        return None
    suggested = move_rule.best_space_id(
        need,
        spaces,
        str(space.get("id")),
        species.get("min_temp_c"),
        species.get("max_temp_c"),
        space_temp,
    )
    if suggested is None:
        _drop_task(plant["id"], "move")
        return None
    return _ensure_task(
        plant["id"],
        plant["user_id"],
        "move",
        {
            "reason_code": code,
            "reason_text": move_rule.reason_text(code),
            "suggested_space_id": suggested,
        },
    )


def _other_tasks(
    plant: dict[str, Any],
    species: dict[str, Any],
    space: dict[str, Any] | None,
    today: date,
) -> list[str]:
    logs = store.list_logs(plant["id"])
    lat = (space or {}).get("latitude")
    created: list[str] = []
    if fertilise_rule.should_fertilise(
        int(species.get("fertilise_interval_days") or 30),
        logs,
        today,
        today.month,
        lat,
    ):
        created.append(_ensure_task(plant["id"], plant["user_id"], "fertilise", {}))
    else:
        _drop_task(plant["id"], "fertilise")
    if rotate_rule.should_rotate(
        bool(species.get("leans_to_light")),
        logs,
        today,
        plant.get("created_at") if isinstance(plant.get("created_at"), datetime) else None,
    ):
        created.append(_ensure_task(plant["id"], plant["user_id"], "rotate", {}))
    else:
        _drop_task(plant["id"], "rotate")
    return created


async def generate(user_id: str, body: GenerateRequest) -> tuple[int, int]:
    seed_species(store)
    spaces = _ensure_spaces(user_id, body.spaces, body.plants, body.latitude, body.longitude)
    created = 0
    updated = 0
    today = date.today()
    for item in body.plants:
        species = match_species(store, item.name, item.scientific_name)
        space = spaces.get(item.space_name.lower())
        last = item.last_watered_at if item.last_watered_known else None
        plant = store.upsert_plant(
            user_id,
            {
                "id": item.id,
                "species_id": species["species_id"] if species else None,
                "nickname": item.name,
                "space_id": space["id"] if space else None,
                "pot_size": item.pot_size,
                "pot_material": item.pot_material,
                "plant_size": item.plant_size,
                "last_watered_at": last,
            },
        )
        weather = await _weather_for(
            user_id, space, body.latitude, body.longitude, body.timezone
        )
        species = species or {}
        for result in (
            _water_task(plant, species, space, weather, today),
            _move_task(plant, species, space, store.list_spaces(user_id), weather, today),
            *_other_tasks(plant, species, space, today),
        ):
            if result == "created":
                created += 1
            elif result == "updated":
                updated += 1
    if not body.plants:
        for plant in store.list_plants(user_id):
            species = store.get_species(plant.get("species_id")) or {}
            space = store.get_space(plant.get("space_id"))
            weather = await _weather_for(
                user_id, space, body.latitude, body.longitude, body.timezone
            )
            for result in (
                _water_task(plant, species, space, weather, today),
                _move_task(plant, species, space, store.list_spaces(user_id), weather, today),
                *_other_tasks(plant, species, space, today),
            ):
                if result == "created":
                    created += 1
                elif result == "updated":
                    updated += 1
    return created, updated


async def generate_and_today(user_id: str, body: GenerateRequest):
    created, updated = await generate(user_id, body)
    today = build_today(user_id, opened_app=body.opened_app)
    from app.services.tasks.supabase_sync import persist_user

    persist_user(user_id, store)
    return created, updated, today
