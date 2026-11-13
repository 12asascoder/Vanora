from __future__ import annotations

import logging
from typing import Any

import httpx

from app.config import settings
from app.sources.base import IdentifyCandidate

log = logging.getLogger(__name__)
PLANTNET_IDENTIFY = "https://my-api.plantnet.org/v2/identify/all"
_GENERIC = {"", "plant", "plants", "unknown", "houseplant", "this plant", "not plant"}


class PlantNetAdapter:
    source_id = "plantnet"

    def available(self) -> bool:
        return bool(settings.plantnet_api_key)

    def identify(self, image: bytes) -> list[IdentifyCandidate]:
        if not self.available():
            return []
        try:
            with httpx.Client(timeout=8.0) as client:
                response = client.post(
                    PLANTNET_IDENTIFY,
                    params={"api-key": settings.plantnet_api_key, "include-related-images": "false"},
                    files={"images": ("plant.jpg", image, "image/jpeg")},
                    data={"organs": "auto"},
                )
                response.raise_for_status()
                payload: dict[str, Any] = response.json()
        except httpx.HTTPError as exc:
            log.warning("Pl@ntNet identify failed: %s", exc)
            return []

        hits: list[IdentifyCandidate] = []
        for result in payload.get("results", [])[:5]:
            score = float(result.get("score") or 0)
            species = result.get("species") or {}
            scientific = str(species.get("scientificNameWithoutAuthor") or species.get("scientificName") or "")
            commons = [str(n) for n in (species.get("commonNames") or []) if str(n).strip()]
            common = next(
                (n for n in commons if " ".join(n.lower().replace("_", " ").split()) not in _GENERIC),
                "",
            )
            if not common and not scientific:
                continue
            hits.append(
                IdentifyCandidate(
                    common_name=common or scientific,
                    scientific_name=scientific,
                    confidence=score,
                    source_id=self.source_id,
                    raw={"score": score},
                )
            )
        return hits
