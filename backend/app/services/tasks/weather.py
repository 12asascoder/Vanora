from __future__ import annotations

from datetime import UTC, datetime
from typing import Any

import httpx

OPEN_METEO = "https://api.open-meteo.com/v1/forecast"


def summarise(days: list[dict[str, Any]]) -> dict[str, float | None]:
    temps: list[float] = []
    hums: list[float] = []
    rains: list[float] = []
    for row in days[:7]:
        temp = row.get("temp_c")
        humidity = row.get("humidity")
        rain = row.get("rain_mm")
        if isinstance(temp, int | float):
            temps.append(float(temp))
        if isinstance(humidity, int | float):
            hums.append(float(humidity))
        if isinstance(rain, int | float):
            rains.append(float(rain))
    avg_temp = sum(temps) / len(temps) if temps else None
    avg_hum = sum(hums) / len(hums) if hums else None
    rain_total = sum(rains) if rains else None
    return {
        "avg_temp_c": avg_temp,
        "avg_humidity": avg_hum,
        "rain_mm": rain_total,
    }


def parse_open_meteo(payload: dict[str, Any]) -> list[dict[str, Any]]:
    daily = payload.get("daily") or {}
    times = daily.get("time") or []
    tmax = daily.get("temperature_2m_max") or []
    tmin = daily.get("temperature_2m_min") or []
    humidity = daily.get("relative_humidity_2m_mean") or []
    rain = daily.get("precipitation_sum") or []
    rows: list[dict[str, Any]] = []
    for index, day in enumerate(times):
        high = tmax[index] if index < len(tmax) else None
        low = tmin[index] if index < len(tmin) else None
        temp = None
        if isinstance(high, int | float) and isinstance(low, int | float):
            temp = (float(high) + float(low)) / 2.0
        elif isinstance(high, int | float):
            temp = float(high)
        rows.append(
            {
                "date": day,
                "temp_c": temp,
                "humidity": humidity[index] if index < len(humidity) else None,
                "rain_mm": rain[index] if index < len(rain) else None,
            }
        )
    return rows


async def fetch_forecast(
    latitude: float,
    longitude: float,
    timezone: str | None,
) -> list[dict[str, Any]]:
    params = {
        "latitude": latitude,
        "longitude": longitude,
        "daily": (
            "temperature_2m_max,temperature_2m_min,"
            "relative_humidity_2m_mean,precipitation_sum"
        ),
        "forecast_days": 7,
        "timezone": timezone or "auto",
    }
    async with httpx.AsyncClient(timeout=12.0) as client:
        response = await client.get(OPEN_METEO, params=params)
        response.raise_for_status()
        return parse_open_meteo(response.json())


def snapshot_row(
    user_id: str,
    space_id: str | None,
    latitude: float,
    longitude: float,
    timezone: str | None,
    days: list[dict[str, Any]],
) -> dict[str, Any]:
    return {
        "user_id": user_id,
        "space_id": space_id,
        "latitude": latitude,
        "longitude": longitude,
        "timezone": timezone,
        "fetched_at": datetime.now(UTC).isoformat(),
        "days": days,
    }
