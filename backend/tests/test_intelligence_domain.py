from __future__ import annotations

from app.domain.plants import FieldValue, SourceRef, conflict_resolve, provenanced_from_seed_plant
from app.services.identify import decision_band, merge_candidates
from app.sources.base import IdentifyCandidate


def test_seed_plant_gets_capped_confidence():
    plant = provenanced_from_seed_plant(
        {
            "id": "snake",
            "commonName": "Snake plant",
            "botanicalName": "Dracaena trifasciata",
            "lightMinHours": 0,
            "lightMaxHours": 6,
            "waterNeeds": "low",
            "purposes": {"air": 0.95, "easy": 0.9},
            "spaces": ["indoor"],
            "toxicToPets": True,
            "climateZones": ["tropical"],
            "careSummary": "Low water",
            "indoorOk": True,
            "outdoorOk": True,
            "matureSizeCm": 80,
            "humidity": "low",
            "tempMinC": 15,
            "tempMaxC": 35,
            "difficulty": "easiest",
            "imageRef": "plant-snakePlant-healthy",
        }
    )
    assert plant.toxic_to_pets is not None
    assert plant.toxic_to_pets.confidence <= 0.55
    assert plant.purposes["air"].value <= 0.45


def test_conflict_resolve_toxicity_conservative():
    a = FieldValue(value=False, confidence=0.8, sources=[SourceRef(source_id="a")])
    b = FieldValue(value=True, confidence=0.5, sources=[SourceRef(source_id="b")])
    merged = conflict_resolve([a, b], safety_field=True)
    assert merged.value is True
    assert merged.conflict is True


def test_merge_candidates_agreement_boosts():
    left = [IdentifyCandidate("Snake plant", "Dracaena trifasciata", 0.7, "plantnet")]
    right = [IdentifyCandidate("Snake plant", "Dracaena trifasciata", 0.6, "coreml")]
    merged = merge_candidates([left], coreml=right)
    assert merged
    assert merged[0].confidence >= 0.7
    assert decision_band(0.8) == "high"
    assert decision_band(0.5) == "medium"
    assert decision_band(0.2) == "low"
