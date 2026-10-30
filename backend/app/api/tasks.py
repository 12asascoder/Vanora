from fastapi import APIRouter, Depends, HTTPException, Query

from app.schemas.tasks import (
    GenerateRequest,
    GenerateResponse,
    MoveRequest,
    SnoozeRequest,
    SpaceLightRequest,
    TodayResponse,
)
from app.services.auth import current_user
from app.services.tasks.actions import complete_task, move_plant, set_space_light, snooze_task
from app.services.tasks.generate import generate_and_today
from app.services.tasks.today import build_today

router = APIRouter()


def resolve_user(jwt_user: str, requested: str | None) -> str:
    if jwt_user not in {"anonymous", "anon"} and not jwt_user.startswith("anon-"):
        return jwt_user
    if requested:
        return requested
    return jwt_user


@router.post("/tasks/generate", response_model=GenerateResponse)
async def generate_tasks(
    body: GenerateRequest,
    jwt_user: str = Depends(current_user),
) -> GenerateResponse:
    user_id = resolve_user(jwt_user, body.user_id)
    created, updated, today = await generate_and_today(user_id, body)
    return GenerateResponse(created=created, updated=updated, today=today)


@router.get("/tasks/today", response_model=TodayResponse)
async def tasks_today(
    user_id: str | None = Query(default=None),
    jwt_user: str = Depends(current_user),
) -> TodayResponse:
    resolved = resolve_user(jwt_user, user_id)
    return build_today(resolved, opened_app=True)


@router.post("/tasks/{task_id}/complete", response_model=TodayResponse)
async def mark_complete(
    task_id: str,
    user_id: str | None = Query(default=None),
    jwt_user: str = Depends(current_user),
) -> TodayResponse:
    resolved = resolve_user(jwt_user, user_id)
    return await complete_task(task_id, resolved)


@router.post("/tasks/{task_id}/snooze", response_model=TodayResponse)
async def snooze(
    task_id: str,
    body: SnoozeRequest,
    user_id: str | None = Query(default=None),
    jwt_user: str = Depends(current_user),
) -> TodayResponse:
    resolved = resolve_user(jwt_user, user_id)
    return await snooze_task(task_id, resolved, body.days)


@router.post("/plants/{plant_id}/move", response_model=TodayResponse)
async def move(
    plant_id: str,
    body: MoveRequest,
    user_id: str | None = Query(default=None),
    jwt_user: str = Depends(current_user),
) -> TodayResponse:
    resolved = resolve_user(jwt_user, user_id)
    return await move_plant(plant_id, resolved, body.space_id)


@router.post("/spaces/{space_id}/light", response_model=TodayResponse)
async def space_light(
    space_id: str,
    body: SpaceLightRequest,
    user_id: str | None = Query(default=None),
    jwt_user: str = Depends(current_user),
) -> TodayResponse:
    resolved = resolve_user(jwt_user, user_id)
    return await set_space_light(space_id, resolved, body.light_level, body.has_direct_sun)


@router.post("/internal/ingest")
async def ingest(jwt_user: str = Depends(current_user)) -> dict[str, str]:
    if jwt_user == "anonymous":
        from app.config import settings

        if settings.app_env == "production":
            raise HTTPException(status_code=401, detail="Sign in required.")
    from ingestion.care.pipeline import run_pipeline

    result = await run_pipeline()
    return {"status": "ok", "message": result}
