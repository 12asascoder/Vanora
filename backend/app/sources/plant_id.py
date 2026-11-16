from __future__ import annotations

import logging
from typing import Any

import httpx

from app.config import settings
from app.sources.base import IdentifyCandidate

log = logging.getLogger(__name__)


class PlantIdAdapter:
    """Plant.id (kindwise) adapter — enabled only when PLANT_ID_API_KEY is set."""

    source_id = "plant_id"
    # ponytail: URL from community v3 examples; confirm against a live response once a key is set.
    endpoint = "https://api.plant.id/v3/identification"
    last_is_plant: tuple[bool, float] | None = None

    def available(self) -> bool:
        return bool(getattr(settings, "plant_id_api_key", "") or "")

    def identify(self, image: bytes) -> list[IdentifyCandidate]:
        self.last_is_plant = None
        key = getattr(settings, "plant_id_api_key", "") or ""
        if not key:
            return []
        import base64

        try:
            with httpx.Client(timeout=12.0) as client:
                response = client.post(
                    self.endpoint,
                    headers={"Api-Key": key},
                    params={"details": "common_names"},
                    json={"images": [base64.b64encode(image).decode("ascii")]},
                )
                response.raise_for_status()
                payload: dict[str, Any] = response.json()
        except httpx.HTTPError as exc:
            log.warning("Plant.id identify failed: %s", exc)
            return []

        self.last_is_plant = parse_is_plant(payload)
        suggestions = (
            ((payload.get("result") or {}).get("classification") or {}).get("suggestions") or []
        )
        hits: list[IdentifyCandidate] = []
        for item in suggestions[:5]:
            name = str(item.get("name") or "")
            details = item.get("details") or {}
            commons = details.get("common_names") or []
            common = str(commons[0]) if commons else name
            hits.append(
                IdentifyCandidate(
                    common_name=common,
                    scientific_name=name,
                    confidence=float(item.get("probability") or 0),
                    source_id=self.source_id,
                    raw=item if isinstance(item, dict) else {},
                )
            )
        return hits


def parse_is_plant(payload: dict[str, Any]) -> tuple[bool, float] | None:
    """Plant.id `result.is_plant` -> (binary, probability), or None when absent."""
    block = (payload.get("result") or {}).get("is_plant")
    if not isinstance(block, dict) or "probability" not in block:
        return None
    probability = float(block.get("probability") or 0)
    threshold = float(block.get("threshold") or 0.5)
    binary = block.get("binary")
    return (bool(binary) if binary is not None else probability >= threshold), probability
