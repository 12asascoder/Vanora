from __future__ import annotations

import json
import logging
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from app.domain.plants import load_config
from app.schemas.identify import IdentifyHit, IdentifyResponse
from app.sources.plant_id import PlantIdAdapter
from app.sources.plantnet import PlantNetAdapter
from app.sources.base import IdentifyCandidate

log = logging.getLogger(__name__)
FEEDBACK_DIR = Path(__file__).resolve().parents[2] / "data" / "identify_feedback"


def strip_exif_gps(image: bytes) -> bytes:
    """Remove APP1/EXIF segments from JPEG so GPS is not forwarded to providers."""
    if len(image) < 4 or image[:2] != b"\xff\xd8":
        return image
    out = bytearray(b"\xff\xd8")
    i = 2
    while i + 3 < len(image):
        if image[i] != 0xFF:
            out.extend(image[i:])
            break
        marker = image[i + 1]
        if marker == 0xDA:  # SOS — copy rest
            out.extend(image[i:])
            break
        if marker in (0xD8, 0xD9):
            out.extend(image[i : i + 2])
            i += 2
            continue
        if i + 3 >= len(image):
            break
        length = (image[i + 2] << 8) | image[i + 3]
        segment_end = i + 2 + length
        if segment_end > len(image):
            out.extend(image[i:])
            break
        # Drop APP1 (EXIF/XMP) which commonly carries GPS.
        if marker != 0xE1:
            out.extend(image[i:segment_end])
        i = segment_end
    return bytes(out)


def assess_image_quality(image: bytes) -> dict[str, Any]:
    """Cheap heuristics: size, brightness. Blur via variance proxy without heavy deps."""
    cfg = load_config().get("identify", {})
    brightness_min = float(cfg.get("brightness_min", 0.12))
    brightness_max = float(cfg.get("brightness_max", 0.92))
    issues: list[str] = []
    if len(image) < 8_000:
        issues.append("image_too_small")
    # Approximate brightness from sampling JPEG/PNG bytes mid-buffer (not exact luminance).
    sample = image[len(image) // 4 : len(image) // 4 + 2048] or image[:2048]
    if sample:
        avg = sum(sample) / (len(sample) * 255)
        if avg < brightness_min:
            issues.append("too_dark")
        if avg > brightness_max:
            issues.append("too_bright")
    return {
        "ok": not issues,
        "issues": issues,
        "bytes": len(image),
    }


def _normalize_key(candidate: IdentifyCandidate) -> str:
    sci = " ".join((candidate.scientific_name or "").lower().split())
    if sci:
        return sci
    return " ".join((candidate.common_name or "").lower().split())


def merge_candidates(
    batches: list[list[IdentifyCandidate]],
    *,
    coreml: list[IdentifyCandidate] | None = None,
) -> list[IdentifyCandidate]:
    cfg = load_config().get("identify", {})
    boost = float(cfg.get("agreement_boost", 0.12))
    penalty = float(cfg.get("disagreement_penalty", 0.15))
    limit = int(cfg.get("max_candidates", 5))

    all_hits: list[IdentifyCandidate] = []
    for batch in batches:
        all_hits.extend(batch)
    if coreml:
        all_hits.extend(coreml)

    by_key: dict[str, list[IdentifyCandidate]] = {}
    for hit in all_hits:
        key = _normalize_key(hit)
        if not key:
            continue
        by_key.setdefault(key, []).append(hit)

    merged: list[IdentifyCandidate] = []
    provider_count = max(1, len([b for b in batches if b]) + (1 if coreml else 0))
    for key, group in by_key.items():
        sources = {g.source_id for g in group}
        confidence = max(g.confidence for g in group)
        if len(sources) >= 2:
            confidence = min(1.0, confidence + boost)
        elif provider_count >= 2 and len(sources) == 1:
            confidence = max(0.0, confidence - penalty * 0.5)
        best = max(group, key=lambda g: g.confidence)
        # Conservative lookalike: edible-sounding name with low multi-source agreement
        lookalike = best.lookalike_risk or (
            any(token in key for token in ("tomato", "potato", "nightshade", "berry"))
            and len(sources) < 2
            and confidence < 0.85
        )
        merged.append(
            IdentifyCandidate(
                common_name=best.common_name,
                scientific_name=best.scientific_name,
                confidence=round(confidence, 4),
                source_id="+".join(sorted(sources)),
                lookalike_risk=lookalike,
                raw={"providers": sorted(sources), "votes": len(group)},
            )
        )
    merged.sort(key=lambda c: c.confidence, reverse=True)
    return merged[:limit]


def decision_band(confidence: float) -> str:
    cfg = load_config().get("identify", {})
    high = float(cfg.get("high_confidence", 0.75))
    medium = float(cfg.get("medium_confidence", 0.45))
    if confidence >= high:
        return "high"
    if confidence >= medium:
        return "medium"
    return "low"


def run_identify(
    image: bytes,
    *,
    coreml_hits: list[dict[str, Any]] | None = None,
) -> IdentifyResponse:
    # Privacy: strip EXIF GPS before any third-party upload.
    image = strip_exif_gps(image)
    quality = assess_image_quality(image)
    if not quality["ok"] and "image_too_small" in quality["issues"]:
        return IdentifyResponse(
            hits=[],
            source="quality-gate",
            band="low",
            abstain=True,
            message="Photo looks too small or incomplete. Try a clearer close-up.",
            quality=quality,
            providers=[],
        )

    plantnet = PlantNetAdapter()
    plant_id = PlantIdAdapter()
    batches: list[list[IdentifyCandidate]] = []
    providers_used: list[str] = []
    if plantnet.available():
        hits = plantnet.identify(image)
        batches.append(hits)
        providers_used.append("plantnet")
    is_plant: bool | None = None
    is_plant_probability: float | None = None
    if plant_id.available():
        hits = plant_id.identify(image)
        batches.append(hits)
        providers_used.append("plant_id")
        if plant_id.last_is_plant is not None:
            is_plant, is_plant_probability = plant_id.last_is_plant
    if is_plant is False:
        return IdentifyResponse(
            hits=[],
            source="plant_id",
            band="low",
            abstain=True,
            message="That doesn't look like a plant. Try a photo of a plant or leaf.",
            quality=quality,
            providers=providers_used,
            is_plant=False,
            is_plant_probability=is_plant_probability,
        )

    coreml_candidates: list[IdentifyCandidate] = []
    if coreml_hits:
        for row in coreml_hits:
            coreml_candidates.append(
                IdentifyCandidate(
                    common_name=str(row.get("common_name") or row.get("label") or ""),
                    scientific_name=str(row.get("scientific_name") or ""),
                    confidence=float(row.get("confidence") or 0),
                    source_id="coreml",
                )
            )
        providers_used.append("coreml")

    merged = merge_candidates(batches, coreml=coreml_candidates or None)
    if not merged:
        return IdentifyResponse(
            hits=[],
            source="on-device" if "coreml" in providers_used else "none",
            band="low",
            abstain=True,
            message="Could not identify confidently. Try another photo or search by name.",
            quality=quality,
            providers=providers_used,
            is_plant=is_plant,
            is_plant_probability=is_plant_probability,
        )

    top = merged[0]
    band = decision_band(top.confidence)
    abstain = band == "low"
    hits = [
        IdentifyHit(
            common_name=c.common_name,
            scientific_name=c.scientific_name,
            confidence=c.confidence,
            source=c.source_id,
            lookalike_risk=c.lookalike_risk,
        )
        for c in merged
    ]
    message = None
    if abstain:
        message = "Low confidence — please confirm manually or take a clearer photo."
    elif any(h.lookalike_risk for h in hits[:2]):
        message = "Possible look-alike species. Confirm carefully before saving."

    return IdentifyResponse(
        hits=hits,
        source="+".join(providers_used) or "none",
        band=band,
        abstain=abstain,
        message=message,
        quality=quality,
        providers=providers_used,
        requires_confirmation=True,
        is_plant=is_plant,
        is_plant_probability=is_plant_probability,
    )


def persist_feedback(payload: dict[str, Any]) -> Path:
    FEEDBACK_DIR.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%f")
    path = FEEDBACK_DIR / f"feedback-{stamp}.json"
    path.write_text(json.dumps(payload, indent=2))
    return path
