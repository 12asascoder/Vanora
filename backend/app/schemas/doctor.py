from datetime import datetime

from pydantic import BaseModel, Field


class BoundingBox(BaseModel):
    x: float
    y: float
    width: float
    height: float


class DetectResponse(BaseModel):
    species: str
    common_name: str
    confidence: float
    bounding_box: BoundingBox | None = None
    message: str | None = None


class CareStep(BaseModel):
    id: str
    title: str
    detail: str
    order: int
    source: str | None = None
    source_url: str | None = None


class DiagnoseResponse(BaseModel):
    id: str
    plant_name: str
    scientific_name: str
    issue: str
    severity: str
    confidence: float
    summary: str
    causes: list[str]
    steps: list[CareStep]
    location: str = "Near Balcony"
    scanned_at: datetime
    status: str
    image_path: str | None = None
    needs_clearer_photo: bool = False


class RecoveryTask(BaseModel):
    id: str
    title: str
    detail: str
    day_index: int
    due_date: datetime
    is_complete: bool = False
    is_due_today: bool = False


class RecoveryCheckin(BaseModel):
    id: str
    day_index: int
    status: str
    notes: str | None = None
    created_at: datetime
    image_path: str | None = None


class RecoveryPlan(BaseModel):
    id: str
    diagnosis_id: str
    plant_name: str
    issue: str
    current_day: int = 1
    total_days: int = 14
    status: str = "in_progress"
    xp_awarded: int = 40
    tasks: list[RecoveryTask] = Field(default_factory=list)
    checkins: list[RecoveryCheckin] = Field(default_factory=list)


class RecoveryCreate(BaseModel):
    diagnosis_id: str


class HistoryItem(BaseModel):
    id: str
    plant_name: str
    issue: str
    status: str
    scanned_at: datetime
    image_path: str | None = None


class HealthResponse(BaseModel):
    status: str = "ok"
    service: str = "plantpot-doctor"
    model_loaded: bool = False
    model_classes: int = 0
