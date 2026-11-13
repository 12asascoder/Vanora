from __future__ import annotations

from fastapi import APIRouter
from pydantic import BaseModel, Field

from app.services.recommend import RecommendationEngine, RecommendationProfile

router = APIRouter(tags=["recommend"])


class RecommendRequest(BaseModel):
    goals: list[str] = Field(default_factory=list)
    spaces: list[str] = Field(default_factory=list)
    sun_hours: float = 4.5
    climate_zone: str = "tropical"
    has_pets: bool = False
    prefers_easy: bool = False
    max_size_cm: float | None = None
    limit: int = 5


class RecommendItem(BaseModel):
    id: str
    common_name: str
    botanical_name: str
    image_ref: str
    score: float
    reason: str
    relaxed: bool
    care_summary: str
    confidence: float = 0.55
    warnings: list[str] = Field(default_factory=list)
    sources: list[str] = Field(default_factory=list)


class RecommendResponse(BaseModel):
    items: list[RecommendItem]
    count: int


@router.post("/v1/plants/recommend", response_model=RecommendResponse)
def recommend_plants(body: RecommendRequest) -> RecommendResponse:
    profile = RecommendationProfile(
        goals=set(body.goals),
        spaces=set(body.spaces),
        sun_hours=body.sun_hours,
        climate_zone=body.climate_zone,
        has_pets=body.has_pets,
        prefers_easy=body.prefers_easy,
        max_size_cm=body.max_size_cm,
        limit=max(body.limit, 1),
    )
    ranked = RecommendationEngine().get_recommendations(profile)
    items = [
        RecommendItem(
            id=str(item.plant.get("id", "")),
            common_name=str(item.plant.get("commonName", "")),
            botanical_name=str(item.plant.get("botanicalName", "")),
            image_ref=str(item.plant.get("imageRef", "")),
            score=item.score,
            reason=item.reason,
            relaxed=item.relaxed,
            care_summary=str(item.plant.get("careSummary", "")),
            confidence=item.confidence,
            warnings=list(item.warnings),
            sources=list(item.sources),
        )
        for item in ranked
    ]
    return RecommendResponse(items=items, count=len(items))
