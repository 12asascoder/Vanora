from __future__ import annotations

from datetime import UTC, datetime, timedelta
from uuid import uuid4

from app.db.knowledge import knowledge_rows, protocol_days_for, schedule_recovery_tasks
from app.schemas.doctor import (
    DiagnoseResponse,
    HistoryItem,
    RecoveryPlan,
    RecoveryTask,
)

FALLBACK_STEP = {
    "title": "Scout and continue ongoing care",
    "detail": (
        "Check new growth, keep airflow, and note whether symptoms are slowing. "
        "Recovery is measured across days, not one fix."
    ),
    "source_name": "Plant Habor recovery protocol",
    "source_url": "",
}


class MemoryStore:
    def __init__(self) -> None:
        self.diagnoses: dict[str, DiagnoseResponse] = {}
        self.plans: dict[str, RecoveryPlan] = {}
        self.owner: dict[str, str] = {}

    def save_diagnosis(self, user_id: str, item: DiagnoseResponse) -> DiagnoseResponse:
        self.diagnoses[item.id] = item
        self.owner[item.id] = user_id
        return item

    def list_history(self, user_id: str) -> list[HistoryItem]:
        rows = [
            HistoryItem(
                id=item.id,
                plant_name=item.plant_name,
                issue=item.issue,
                status=item.status,
                scanned_at=item.scanned_at,
                image_path=item.image_path,
            )
            for item in self.diagnoses.values()
            if self.owner.get(item.id) == user_id
        ]
        return sorted(rows, key=lambda row: row.scanned_at, reverse=True)

    def get_diagnosis(self, diagnosis_id: str, user_id: str) -> DiagnoseResponse | None:
        item = self.diagnoses.get(diagnosis_id)
        if item and self.owner.get(diagnosis_id) == user_id:
            return item
        return None

    def save_plan(self, user_id: str, plan: RecoveryPlan) -> RecoveryPlan:
        self.plans[plan.id] = plan
        self.owner[plan.id] = user_id
        return plan

    def get_plan(self, plan_id: str, user_id: str) -> RecoveryPlan | None:
        plan = self.plans.get(plan_id)
        if plan and self.owner.get(plan_id) == user_id:
            return plan
        return None


store = MemoryStore()


def _sourced_from_diagnosis(diagnosis: DiagnoseResponse) -> list[dict]:
    if diagnosis.needs_clearer_photo:
        return []
    issue = diagnosis.issue
    if diagnosis.severity.lower() == "healthy" or issue.lower() in {"healthy plant", "healthy"}:
        return []
    knowledge = knowledge_rows(issue)
    if knowledge:
        return [
            {
                "title": row.get("title", ""),
                "detail": row.get("detail", ""),
                "source_name": row.get("source_name", ""),
                "source_url": row.get("source_url", ""),
            }
            for row in knowledge
        ]
    return [
        {
            "title": step.title,
            "detail": step.detail,
            "source_name": step.source or "",
            "source_url": step.source_url or "",
        }
        for step in diagnosis.steps
        if step.title
    ]


def build_plan(diagnosis: DiagnoseResponse) -> RecoveryPlan:
    sourced = _sourced_from_diagnosis(diagnosis)
    if sourced:
        total_days = protocol_days_for(diagnosis.issue, len(sourced))
    else:
        sourced = [FALLBACK_STEP]
        total_days = 7
    scheduled = schedule_recovery_tasks(sourced, total_days)
    today = datetime.now(UTC)
    tasks: list[RecoveryTask] = []
    for item in scheduled:
        day_index = int(item["day"])
        due = today + timedelta(days=day_index - 1)
        tasks.append(
            RecoveryTask(
                id=str(uuid4()),
                title=item["title"],
                detail=item["detail"],
                day_index=day_index,
                due_date=due,
                is_complete=False,
                is_due_today=day_index == 1,
            )
        )
    return RecoveryPlan(
        id=str(uuid4()),
        diagnosis_id=diagnosis.id,
        plant_name=diagnosis.plant_name,
        issue=diagnosis.issue,
        current_day=1,
        total_days=total_days,
        status="in_progress",
        xp_awarded=40,
        tasks=tasks,
        checkins=[],
    )
