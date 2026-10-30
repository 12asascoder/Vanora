from datetime import UTC, datetime
from uuid import uuid4

from app.db.knowledge import lookup_disease, lookup_species
from app.db.store import build_plan, store
from app.ml.inference import classify, detect_plant
from app.schemas.doctor import BoundingBox, DiagnoseResponse, RecoveryCheckin, RecoveryPlan


def run_detect(image_bytes: bytes) -> dict:
    label, confidence, box = detect_plant(image_bytes)
    species = lookup_species(label)
    message = None
    if label == "not_plant" or confidence < 0.4:
        message = "Point the camera at a plant. We need a clearer photo to continue."
    return {
        "species": species["scientific"],
        "common_name": species["common"],
        "confidence": confidence,
        "bounding_box": BoundingBox(x=box[0], y=box[1], width=box[2], height=box[3]),
        "message": message,
    }


def run_diagnose(
    image_bytes: bytes,
    notes: str,
    user_id: str,
    plant_id: str | None,
) -> DiagnoseResponse:
    result = classify(image_bytes, notes)
    species = lookup_species(result.host)
    disease = lookup_disease(result.disease)
    needs_clearer = result.is_unsure
    summary = result.explanation or disease["summary"]
    if needs_clearer:
        summary = result.explanation
    item = DiagnoseResponse(
        id=str(uuid4()),
        plant_name=species["common"] if result.host else "Houseplant",
        scientific_name=species["scientific"] if result.host else "Unknown",
        issue=disease["name"],
        severity=disease["severity"],
        confidence=result.confidence,
        summary=summary,
        causes=disease["causes"],
        steps=disease["steps"],
        location="Near Balcony",
        scanned_at=datetime.now(UTC),
        status="Needs a clearer photo" if needs_clearer else disease["severity"],
        image_path=None,
        needs_clearer_photo=needs_clearer,
    )
    _ = plant_id
    return store.save_diagnosis(user_id, item)


def run_recovery(diagnosis_id: str, user_id: str) -> RecoveryPlan:
    diagnosis = store.get_diagnosis(diagnosis_id, user_id)
    if diagnosis is None:
        raise KeyError("diagnosis")
    return store.save_plan(user_id, build_plan(diagnosis))


def complete_task(plan_id: str, task_id: str, user_id: str) -> RecoveryPlan:
    plan = store.get_plan(plan_id, user_id)
    if plan is None:
        raise KeyError("plan")
    for task in plan.tasks:
        if task.id == task_id:
            task.is_complete = True
    return plan


def add_checkin(plan_id: str, image_bytes: bytes, notes: str, user_id: str) -> RecoveryPlan:
    plan = store.get_plan(plan_id, user_id)
    if plan is None:
        raise KeyError("plan")
    result = classify(image_bytes, notes)
    if result.is_unsure:
        status = "stable"
    elif result.is_healthy:
        status = "improving"
    else:
        status = "worse"
    plan.checkins.append(
        RecoveryCheckin(
            id=str(uuid4()),
            day_index=plan.current_day,
            status=status,
            notes=notes,
            created_at=datetime.now(UTC),
            image_path=None,
        )
    )
    plan.status = status
    plan.current_day = min(plan.current_day + 1, plan.total_days)
    if status == "improving" and plan.current_day >= 5:
        plan.status = "healthy"
    return plan
