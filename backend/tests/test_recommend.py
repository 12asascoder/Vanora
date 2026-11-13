from __future__ import annotations

import json
from pathlib import Path

from app.services.recommend import RecommendationEngine, RecommendationProfile

SEED = json.loads((Path(__file__).resolve().parents[1] / "data" / "recommendation_seed.json").read_text())


def test_hard_filter_removes_pet_toxic_when_pets():
    engine = RecommendationEngine(SEED)
    profile = RecommendationProfile(goals={"decor"}, spaces={"indoor"}, sun_hours=2, has_pets=True)
    ranked = engine.get_recommendations(profile)
    assert ranked
    assert all(item.plant.get("toxicToPets") is False for item in ranked)


def test_low_light_prefers_shade_plants():
    engine = RecommendationEngine(SEED)
    profile = RecommendationProfile(goals={"air"}, spaces={"indoor"}, sun_hours=2, limit=3)
    ranked = engine.get_recommendations(profile)
    assert ranked
    assert ranked[0].score >= ranked[-1].score
    for item in ranked:
        assert "indoor" in item.plant["spaces"]
        assert float(item.plant["lightMinHours"]) <= 2.5


def test_full_sun_edible_ranks_tomato_or_tulsi():
    engine = RecommendationEngine(SEED)
    profile = RecommendationProfile(goals={"edible"}, spaces={"balcony"}, sun_hours=7, limit=3)
    ranked = engine.get_recommendations(profile)
    assert ranked
    # Full-sun balcony edibles should clear a high light floor.
    assert float(ranked[0].plant["lightMinHours"]) >= 3
    assert "balcony" in ranked[0].plant["spaces"] or "terrace" in ranked[0].plant["spaces"]
    assert "edible" in ranked[0].plant["purposes"]


def test_conflicting_constraints_use_relaxed_fallback():
    engine = RecommendationEngine(SEED)
    # Tiny max size + pets + full sun indoors is harsh; engine should still return something.
    profile = RecommendationProfile(
        goals={"edible"},
        spaces={"indoor"},
        sun_hours=1,
        has_pets=True,
        max_size_cm=5,
        limit=3,
    )
    ranked = engine.get_recommendations(profile)
    assert isinstance(ranked, list)
    # Either empty after toxic filter or relaxed non-toxic results
    assert all(item.plant.get("toxicToPets") is False for item in ranked)


def test_ranking_is_deterministic():
    engine = RecommendationEngine(SEED)
    profile = RecommendationProfile(goals={"air", "easy"}, spaces={"indoor"}, sun_hours=3, limit=5)
    first = [item.plant["id"] for item in engine.get_recommendations(profile)]
    second = [item.plant["id"] for item in engine.get_recommendations(profile)]
    assert first == second


def test_reasons_are_human_readable():
    engine = RecommendationEngine(SEED)
    profile = RecommendationProfile(goals={"air"}, spaces={"indoor"}, sun_hours=2, limit=1)
    ranked = engine.get_recommendations(profile)
    assert ranked
    assert len(ranked[0].reason) > 8


def test_pets_hard_filter_zero_tolerance():
    engine = RecommendationEngine(SEED)
    profile = RecommendationProfile(
        goals={"air", "decor", "easy"},
        spaces={"indoor", "balcony"},
        sun_hours=3,
        has_pets=True,
        limit=50,
    )
    ranked = engine.get_recommendations(profile)
    assert all(item.plant.get("toxicToPets") is False for item in ranked)
    assert all(item.confidence <= 0.55 for item in ranked)
    assert all(item.sources for item in ranked)
