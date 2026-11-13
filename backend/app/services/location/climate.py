from __future__ import annotations

from dataclasses import dataclass
from functools import lru_cache
from typing import Any

import httpx

from app.config import settings

OPEN_METEO_CLIMATE = "https://climate-api.open-meteo.com/v1/climate"
OPEN_METEO_FORECAST = "https://api.open-meteo.com/v1/forecast"


@dataclass(frozen=True)
class ClimateProfile:
    latitude: float
    longitude: float
    climate_cell: str
    koppen: str
    hardiness_approx: str
    mean_temp_c: float | None
    annual_precip_mm: float | None
    humidity_hint: str
    sources: tuple[str, ...]
    confidence: float
    note: str


def _cell(lat: float, lon: float) -> str:
    return f"{round(lat, 1)}_{round(lon, 1)}"


def _koppen_approx(mean_temp: float | None, precip: float | None) -> str:
    """Coarse Koppen-like label from normals — not a substitute for a full grid."""
    if mean_temp is None:
        return "unknown"
    if mean_temp >= 22:
        if precip is not None and precip < 600:
            return "BSh/Aw-approx"
        return "Af/Am-approx"
    if mean_temp >= 10:
        return "Cfa/Csa-approx"
    return "Dfb-approx"


def _hardiness(mean_temp: float | None) -> str:
    if mean_temp is None:
        return "unknown"
    # Very rough mapping for household guidance only.
    if mean_temp >= 20:
        return "10–13 (warm)"
    if mean_temp >= 15:
        return "8–10"
    if mean_temp >= 10:
        return "6–8"
    return "3–6 (cool)"


@lru_cache(maxsize=256)
def resolve_climate(latitude: float, longitude: float) -> ClimateProfile:
    """Resolve climate cell using Open-Meteo when available; degrade gracefully."""
    mean_temp = None
    precip = None
    sources: list[str] = []
    note = ""
    confidence = 0.35
    try:
        params: dict[str, Any] = {
            "latitude": latitude,
            "longitude": longitude,
            "daily": "temperature_2m_mean,precipitation_sum",
            "timezone": "auto",
            "forecast_days": 7,
        }
        if settings.open_meteo_api_key:
            params["apikey"] = settings.open_meteo_api_key
        with httpx.Client(timeout=8.0) as client:
            response = client.get(OPEN_METEO_FORECAST, params=params)
            response.raise_for_status()
            daily = response.json().get("daily") or {}
            temps = [t for t in (daily.get("temperature_2m_mean") or []) if isinstance(t, (int, float))]
            rains = [r for r in (daily.get("precipitation_sum") or []) if isinstance(r, (int, float))]
            if temps:
                mean_temp = sum(temps) / len(temps)
            if rains:
                precip = sum(rains) * (365 / max(len(rains), 1))
            sources.append("open-meteo")
            confidence = 0.55
            note = "Approx climate from recent forecast normals proxy — not a full Köppen grid."
    except Exception:
        note = "Climate lookup unavailable; using unknown zone with low confidence."
        confidence = 0.2

    humidity = "humid" if (precip or 0) > 1200 else "moderate" if (precip or 0) > 600 else "dry"
    return ClimateProfile(
        latitude=latitude,
        longitude=longitude,
        climate_cell=_cell(latitude, longitude),
        koppen=_koppen_approx(mean_temp, precip),
        hardiness_approx=_hardiness(mean_temp),
        mean_temp_c=round(mean_temp, 1) if mean_temp is not None else None,
        annual_precip_mm=round(precip, 0) if precip is not None else None,
        humidity_hint=humidity,
        sources=tuple(sources) or ("none",),
        confidence=confidence,
        note=note,
    )
