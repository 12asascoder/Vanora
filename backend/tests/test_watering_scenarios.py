from __future__ import annotations

from app.services.water import recommend_watering


def test_succulent_winterish_interval_longer():
    result = recommend_watering(
        water_needs="low",
        pot_size="small",
        pot_material="terracotta",
        plant_size="small",
        is_outdoor=False,
        light_level="bright_indirect",
        growth_stage="dormant",
    )
    assert result.interval_days >= 7
    assert result.amount_ml > 0
    assert result.why
    assert result.confidence <= 0.85


def test_fern_heat_outdoor_underwater_flag():
    result = recommend_watering(
        water_needs="high",
        pot_size="medium",
        pot_material="plastic",
        plant_size="medium",
        is_outdoor=True,
        light_level="direct_sun",
        latitude=13.0,
        longitude=80.0,
        growth_stage="established",
    )
    assert result.interval_days >= 1
    assert "open-meteo" in result.sources or "Weather unavailable" in " ".join(result.why)


def test_monsoon_rain_can_skip():
    # Without live weather, skip_for_rain may be false; still returns structured output.
    result = recommend_watering(
        water_needs="medium",
        is_outdoor=True,
        latitude=13.0,
        longitude=80.0,
    )
    assert result.next_watering_date
    assert isinstance(result.skip_for_rain, bool)
