from __future__ import annotations

import logging

import httpx

from app.config import settings
from app.schemas.identify import IdentifyHit, IdentifyResponse

log = logging.getLogger(__name__)

PLANTNET_IDENTIFY = "https://my-api.plantnet.org/v2/identify/all"
_GENERIC_NAMES = {"", "plant", "plants", "unknown", "houseplant", "this plant", "not plant"}


def _is_generic(name: str) -> bool:
    return " ".join(name.lower().replace("_", " ").split()) in _GENERIC_NAMES


def run_identify(image: bytes) -> IdentifyResponse:
    if settings.plantnet_api_key:
        remote = _plantnet(image)
        if remote.hits:
            return remote
    return IdentifyResponse(hits=[], source="on-device")


def _plantnet(image: bytes) -> IdentifyResponse:
    try:
        with httpx.Client(timeout=8.0) as client:
            response = client.post(
                PLANTNET_IDENTIFY,
                params={"api-key": settings.plantnet_api_key, "include-related-images": "false"},
                files={"images": ("plant.jpg", image, "image/jpeg")},
                data={"organs": "auto"},
            )
            response.raise_for_status()
            payload = response.json()
    except httpx.HTTPError as exc:
        log.warning("PlantNet identify failed: %s", exc)
        return IdentifyResponse(hits=[], source="plantnet-error")

    hits: list[IdentifyHit] = []
    for result in payload.get("results", [])[:5]:
        score = float(result.get("score") or 0)
        species = result.get("species") or {}
        scientific = str(
            species.get("scientificNameWithoutAuthor") or species.get("scientificName") or ""
        )
        commons = [str(name) for name in (species.get("commonNames") or []) if str(name).strip()]
        common = next((name for name in commons if _is_generic(name) is False), "")
        if _is_generic(common):
            common = scientific
        if _is_generic(common) and _is_generic(scientific):
            continue
        hits.append(
            IdentifyHit(
                common_name=common or scientific,
                scientific_name=scientific,
                confidence=score,
                source="Pl@ntNet",
            )
        )
    return IdentifyResponse(hits=hits, source="Pl@ntNet")
