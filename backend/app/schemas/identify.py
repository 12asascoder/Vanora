from typing import Any

from pydantic import BaseModel, Field


class IdentifyHit(BaseModel):
    common_name: str
    scientific_name: str = ""
    confidence: float = 0
    source: str = "catalog"
    lookalike_risk: bool = False


class IdentifyResponse(BaseModel):
    hits: list[IdentifyHit] = Field(default_factory=list)
    source: str = "on-device"
    band: str = "low"
    abstain: bool = False
    message: str | None = None
    quality: dict[str, Any] = Field(default_factory=dict)
    providers: list[str] = Field(default_factory=list)
    requires_confirmation: bool = True
    is_plant: bool | None = None
    is_plant_probability: float | None = None


class IdentifyFeedbackRequest(BaseModel):
    confirmed_common_name: str | None = None
    confirmed_scientific_name: str | None = None
    rejected: bool = False
    top_hit_common_name: str | None = None
    top_hit_confidence: float | None = None
    providers: list[str] = Field(default_factory=list)
    notes: str = ""


class CoreMLHint(BaseModel):
    common_name: str = ""
    scientific_name: str = ""
    confidence: float = 0
    label: str = ""
