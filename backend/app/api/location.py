from __future__ import annotations

from fastapi import APIRouter, Query

from app.services.location import resolve_climate

router = APIRouter(tags=["location"])


@router.get("/v1/location/climate")
def climate(
    latitude: float = Query(...),
    longitude: float = Query(...),
) -> dict:
    profile = resolve_climate(latitude, longitude)
    return {
        "latitude": profile.latitude,
        "longitude": profile.longitude,
        "climate_cell": profile.climate_cell,
        "koppen": profile.koppen,
        "hardiness_approx": profile.hardiness_approx,
        "mean_temp_c": profile.mean_temp_c,
        "annual_precip_mm": profile.annual_precip_mm,
        "humidity_hint": profile.humidity_hint,
        "sources": list(profile.sources),
        "confidence": profile.confidence,
        "note": profile.note,
    }
