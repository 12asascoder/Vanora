from __future__ import annotations

from datetime import date, datetime, timedelta
from typing import Any

REASON_TEXT = {
    "low_light": "Low light alert",
    "too_much_sun": "Too much sun",
    "too_hot": "Too hot here",
    "too_cold": "Too cold here",
}

LIGHT_RANK = {
    "low": 0,
    "medium": 1,
    "bright_indirect": 2,
    "direct_sun": 3,
}

COOLDOWN_DAYS = 21


def move_reason(
    light_need: str,
    space_light: str | None,
    has_direct_sun: bool,
    min_temp_c: float | None,
    max_temp_c: float | None,
    space_temp_c: float | None,
    is_outdoor: bool = False,
) -> str | None:
    if space_light is None:
        return None
    need = LIGHT_RANK.get(light_need, 1)
    have = LIGHT_RANK.get(space_light, 1)
    harsh_sun = is_outdoor or space_light == "direct_sun"
    if has_direct_sun and harsh_sun:
        have = max(have, LIGHT_RANK["direct_sun"])
    if light_need != "direct_sun" and has_direct_sun and harsh_sun and need <= LIGHT_RANK["medium"]:
        return "too_much_sun"
    if have + 1 < need:
        return "low_light"
    if have > need + 1:
        return "too_much_sun"
    if not is_outdoor:
        return None
    if space_temp_c is not None and min_temp_c is not None and space_temp_c < min_temp_c:
        return "too_cold"
    if space_temp_c is not None and max_temp_c is not None and space_temp_c > max_temp_c:
        return "too_hot"
    return None


def reason_text(code: str | None) -> str | None:
    if code is None:
        return None
    return REASON_TEXT.get(code, code.replace("_", " ").title())


def space_score(
    light_need: str,
    space: dict[str, Any],
    min_temp_c: float | None,
    max_temp_c: float | None,
    space_temp_c: float | None,
) -> int:
    light = space.get("light_level")
    if light is None:
        return -100
    outdoor = bool(space.get("is_outdoor"))
    temp = space_temp_c if outdoor else None
    reason = move_reason(
        light_need,
        light,
        bool(space.get("has_direct_sun")),
        min_temp_c,
        max_temp_c,
        temp,
        outdoor,
    )
    if reason is None:
        return 10
    if reason in {"too_hot", "too_cold"}:
        return 0
    return 2


def best_space_id(
    light_need: str,
    spaces: list[dict[str, Any]],
    current_id: str | None,
    min_temp_c: float | None,
    max_temp_c: float | None,
    space_temp_c: float | None,
) -> str | None:
    ranked: list[tuple[int, str]] = []
    current_score = -1
    for space in spaces:
        space_id = str(space.get("id") or "")
        if not space_id:
            continue
        score = space_score(light_need, space, min_temp_c, max_temp_c, space_temp_c)
        if space_id == current_id:
            current_score = score
            continue
        ranked.append((score, space_id))
    if not ranked:
        return None
    ranked.sort(reverse=True)
    best_score, best_id = ranked[0]
    if best_score < 10:
        return None
    if current_score >= best_score:
        return None
    return best_id


def _as_date(value: Any) -> date | None:
    if value is None:
        return None
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    return date.fromisoformat(str(value)[:10])


def last_move_day(logs: list[dict[str, Any]], tasks: list[dict[str, Any]]) -> date | None:
    days: list[date] = []
    for row in logs:
        if row.get("action") != "move":
            continue
        stamp = _as_date(row.get("created_at"))
        if stamp:
            days.append(stamp)
    for row in tasks:
        if row.get("type") != "move":
            continue
        if row.get("status") != "done":
            continue
        stamp = _as_date(row.get("completed_at"))
        if stamp:
            days.append(stamp)
    if not days:
        return None
    return max(days)


def in_cooldown(
    logs: list[dict[str, Any]],
    tasks: list[dict[str, Any]],
    today: date,
) -> bool:
    last = last_move_day(logs, tasks)
    if last is None:
        return False
    return last + timedelta(days=COOLDOWN_DAYS) > today
