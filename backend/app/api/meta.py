from __future__ import annotations

from fastapi import APIRouter

from app.domain.plants import load_config

router = APIRouter(tags=["meta"])


@router.get("/v1/attributions")
def attributions() -> dict:
    cfg = load_config()
    return {
        "attributions": cfg.get("attributions", []),
        "note": "Third-party credits required by source licences. Keys stay server-side.",
    }


@router.get("/v1/intelligence/config")
def intelligence_config_public() -> dict:
    """Public, non-secret thresholds for clients."""
    cfg = load_config()
    return {
        "identify": cfg.get("identify", {}),
        "recommend": {
            k: v
            for k, v in (cfg.get("recommend") or {}).items()
            if k in {"seed_confidence_cap", "purpose", "light", "space", "climate", "difficulty"}
        },
        "watering": {
            k: v
            for k, v in (cfg.get("watering") or {}).items()
            if k
            in {
                "baseline_ml_by_size",
                "heat_above_c",
                "cold_below_c",
                "rain_skip_mm",
                "finger_test_prompt",
            }
        },
    }
