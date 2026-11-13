from __future__ import annotations

from datetime import datetime

from fastapi import APIRouter
from pydantic import BaseModel, Field

from app.services.water import recommend_watering

router = APIRouter(tags=["water"])


class WaterRequest(BaseModel):
    plant_id: str | None = None
    water_needs: str = "medium"
    pot_size: str = "medium"
    pot_material: str = "terracotta"
    plant_size: str = "medium"
    is_outdoor: bool = False
    light_level: str | None = "bright_indirect"
    latitude: float | None = None
    longitude: float | None = None
    last_watered_at: datetime | None = None
    growth_stage: str = "established"
    logs: list[dict] = Field(default_factory=list)


@router.post("/v1/plants/water/recommend")
def water_recommend(body: WaterRequest) -> dict:
    result = recommend_watering(**body.model_dump())
    return {
        "amount_ml": result.amount_ml,
        "interval_days": result.interval_days,
        "next_watering_date": result.next_watering_date,
        "confidence": result.confidence,
        "why": result.why,
        "sources": result.sources,
        "skip_for_rain": result.skip_for_rain,
        "overwater_risk": result.overwater_risk,
        "underwater_risk": result.underwater_risk,
        "finger_test": result.finger_test,
        "abstain": result.abstain,
    }
