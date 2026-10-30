from datetime import date, datetime
from typing import Literal

from pydantic import BaseModel, Field

WaterStyle = Literal["when_top_soil_dry", "when_fully_dry", "keep_evenly_moist"]
LightNeed = Literal["low", "medium", "bright_indirect", "direct_sun"]
PotSize = Literal["small", "medium", "large"]
PotMaterial = Literal["plastic", "terracotta", "ceramic"]
PlantSize = Literal["small", "medium", "large"]
TaskType = Literal["water", "move", "fertilise", "rotate"]
TaskStatus = Literal["pending", "done", "snoozed", "dismissed"]
ReasonCode = Literal["low_light", "too_much_sun", "too_hot", "too_cold"]


class SpaceIn(BaseModel):
    id: str | None = None
    name: str
    light_level: LightNeed | None = None
    has_direct_sun: bool = False
    is_outdoor: bool = False
    latitude: float | None = None
    longitude: float | None = None


class PlantIn(BaseModel):
    id: str
    name: str
    scientific_name: str = ""
    space_name: str = "Living room"
    pot_size: PotSize = "medium"
    pot_material: PotMaterial = "plastic"
    plant_size: PlantSize = "medium"
    last_watered_at: datetime | None = None
    last_watered_known: bool = True


class GenerateRequest(BaseModel):
    user_id: str | None = None
    plants: list[PlantIn] = Field(default_factory=list)
    spaces: list[SpaceIn] = Field(default_factory=list)
    latitude: float | None = None
    longitude: float | None = None
    timezone: str | None = None
    opened_app: bool = True


class SnoozeRequest(BaseModel):
    days: int = Field(ge=1, le=7, default=1)


class MoveRequest(BaseModel):
    space_id: str


class SpaceLightRequest(BaseModel):
    light_level: LightNeed
    has_direct_sun: bool = False


class TaskOut(BaseModel):
    id: str
    plant_id: str
    type: TaskType
    status: TaskStatus
    due_date: date
    reason_code: str | None = None
    reason_text: str | None = None
    suggested_space_id: str | None = None
    needs_soil_check: bool = False
    snoozed_until: date | None = None


class SpaceOut(BaseModel):
    id: str
    name: str
    light_level: LightNeed | None = None
    has_direct_sun: bool = False
    is_outdoor: bool = False
    is_suggested: bool = False


class PlantToday(BaseModel):
    plant_id: str
    name: str
    space_id: str | None = None
    space_name: str
    top_task: TaskOut | None = None
    other_tasks: list[TaskOut] = Field(default_factory=list)
    status_line: str
    button_title: str | None = None
    button_symbol: str | None = None
    needs_soil_check: bool = False
    needs_light_info: bool = False
    next_water_in_days: int | None = None


class TodayResponse(BaseModel):
    tasks_left: int
    summary_text: str
    current_streak: int
    longest_streak: int
    week: list[bool]
    plants: list[PlantToday]
    spaces: list[SpaceOut]
    generated_at: datetime


class GenerateResponse(BaseModel):
    created: int
    updated: int
    today: TodayResponse
