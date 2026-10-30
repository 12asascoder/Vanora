from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile

from app.ml.inference import model_status
from app.schemas.doctor import (
    DetectResponse,
    DiagnoseResponse,
    HealthResponse,
    HistoryItem,
    RecoveryCreate,
    RecoveryPlan,
)
from app.services import doctor as svc
from app.services.auth import current_user

router = APIRouter()


@router.get("/health", response_model=HealthResponse)
async def health() -> HealthResponse:
    status = model_status()
    return HealthResponse(
        model_loaded=bool(status["loaded"]),
        model_classes=int(status["classes"]),
    )


@router.post("/v1/doctor/detect", response_model=DetectResponse)
async def detect(
    image: UploadFile = File(...),
    user_id: str = Depends(current_user),
) -> DetectResponse:
    _ = user_id
    payload = await image.read()
    if not payload:
        raise HTTPException(status_code=400, detail="Please attach a plant photo.")
    return DetectResponse(**svc.run_detect(payload))


@router.post("/v1/doctor/diagnose", response_model=DiagnoseResponse)
async def diagnose(
    image: UploadFile = File(...),
    notes: str = Form(""),
    plant_id: str | None = Form(default=None),
    user_id: str = Depends(current_user),
) -> DiagnoseResponse:
    payload = await image.read()
    if not payload:
        raise HTTPException(status_code=400, detail="Please attach a plant photo.")
    return svc.run_diagnose(payload, notes, user_id, plant_id)


@router.post("/v1/doctor/recovery", response_model=RecoveryPlan)
async def create_recovery(
    body: RecoveryCreate,
    user_id: str = Depends(current_user),
) -> RecoveryPlan:
    try:
        return svc.run_recovery(body.diagnosis_id, user_id)
    except KeyError:
        raise HTTPException(status_code=404, detail="We could not find that diagnosis.") from None


@router.get("/v1/doctor/recovery/{plan_id}", response_model=RecoveryPlan)
async def get_recovery(plan_id: str, user_id: str = Depends(current_user)) -> RecoveryPlan:
    from app.db.store import store

    plan = store.get_plan(plan_id, user_id)
    if plan is None:
        raise HTTPException(status_code=404, detail="Recovery plan not found.")
    return plan


@router.post("/v1/doctor/recovery/{plan_id}/tasks/{task_id}/complete", response_model=RecoveryPlan)
async def complete_task(
    plan_id: str,
    task_id: str,
    user_id: str = Depends(current_user),
) -> RecoveryPlan:
    try:
        return svc.complete_task(plan_id, task_id, user_id)
    except KeyError:
        raise HTTPException(status_code=404, detail="Task or plan not found.") from None


@router.post("/v1/doctor/recovery/{plan_id}/checkin", response_model=RecoveryPlan)
async def checkin(
    plan_id: str,
    image: UploadFile = File(...),
    notes: str = Form(""),
    user_id: str = Depends(current_user),
) -> RecoveryPlan:
    payload = await image.read()
    try:
        return svc.add_checkin(plan_id, payload, notes, user_id)
    except KeyError:
        raise HTTPException(status_code=404, detail="Recovery plan not found.") from None


@router.get("/v1/doctor/history", response_model=list[HistoryItem])
async def history(user_id: str = Depends(current_user)) -> list[HistoryItem]:
    from app.db.store import store

    return store.list_history(user_id)
