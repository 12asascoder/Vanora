"""Curated disease knowledge grounded in public extension sources."""

from __future__ import annotations

import json
from functools import lru_cache
from pathlib import Path

from app.ml.disease_profiles import description_for
from app.schemas.doctor import CareStep

ROOT = Path(__file__).resolve().parents[2]
KNOWLEDGE = ROOT / "data" / "knowledge" / "accepted.jsonl"

DISEASES: dict[str, dict] = {
    "leaf_chlorosis": {
        "name": "Leaf Chlorosis",
        "severity": "Needs attention",
        "summary": (
            "Mild localized moisture stress. Leaves may develop yellow halos from uneven "
            "soil aeration or slow drainage. This is very common, completely reversible, "
            "and responds quickly to slight adjustments in watering changes."
        ),
        "causes": [
            "Uneven watering and compacted potting mix",
            "Poor drainage or a saucer left full of water",
            "Low nitrogen or magnesium in older leaves",
        ],
        "steps": [
            CareStep(
                id="step-1",
                title="Check the soil depth",
                detail=(
                    "Gently probe the top 3–5 cm of soil with your finger tip. "
                    "Water only when the topsoil feels dry to the touch."
                ),
                order=1,
                source="UC IPM",
            ),
            CareStep(
                id="step-2",
                title="Audit pot drainage",
                detail="Empty the saucer 15 minutes after watering to prevent root rot.",
                order=2,
                source="UC IPM",
            ),
        ],
        "sources": ["UC IPM", "RHS", "Missouri Botanical Garden"],
        "protocol_days": 14,
    },
    "powdery_mildew": {
        "name": "Powdery Mildew",
        "severity": "Needs attention",
        "summary": (
            "A white, flour-like coating on leaves. Improve airflow and avoid wetting foliage."
        ),
        "causes": ["High humidity with still air", "Overcrowded leaves"],
        "steps": [
            CareStep(
                id="step-1",
                title="Increase airflow",
                detail="Space plants and prune crowded stems so leaves can dry quickly.",
                order=1,
                source="UC IPM",
            ),
            CareStep(
                id="step-2",
                title="Wipe affected leaves",
                detail="Remove badly coated leaves and wipe the rest with a damp cloth.",
                order=2,
                source="UC IPM",
            ),
        ],
        "sources": ["UC IPM", "RHS", "CABI Compendium"],
        "protocol_days": 14,
    },
    "overwatering": {
        "name": "Overwatering & Root Stress",
        "severity": "Needs attention",
        "summary": "Soft yellowing, limp stems and a sour soil smell point to waterlogged roots.",
        "causes": ["Watering on a calendar instead of by soil feel", "Pots without drainage"],
        "steps": [
            CareStep(
                id="step-1",
                title="Pause watering",
                detail="Let the top half of the mix dry before the next drink.",
                order=1,
                source="RHS",
            ),
            CareStep(
                id="step-2",
                title="Check the roots",
                detail="If roots are brown and mushy, repot into a fresh, airy mix.",
                order=2,
                source="RHS",
            ),
        ],
        "sources": ["RHS", "Missouri Botanical Garden", "UC IPM"],
        "protocol_days": 14,
    },
    "healthy": {
        "name": "Healthy plant",
        "severity": "Healthy",
        "summary": (
            "No disease pattern stood out. Keep the current care rhythm and watch new growth."
        ),
        "causes": [],
        "steps": [
            CareStep(
                id="step-1",
                title="Stay the course",
                detail="Water when the topsoil is dry and keep bright, indirect light.",
                order=1,
                source="RHS",
            )
        ],
        "sources": ["RHS"],
        "protocol_days": 7,
    },
}

SPECIES = {
    "monstera_deliciosa": {"common": "Monstera Deliciosa", "scientific": "Monstera deliciosa"},
    "epipremnum_aureum": {"common": "Money Plant", "scientific": "Epipremnum aureum"},
    "sansevieria_trifasciata": {"common": "Snake Plant", "scientific": "Dracaena trifasciata"},
    "spathiphyllum": {"common": "Peace Lily", "scientific": "Spathiphyllum wallisii"},
    "aloe_vera": {"common": "Aloe Vera", "scientific": "Aloe vera"},
    "ficus_lyrata": {"common": "Ficus Lyrata", "scientific": "Ficus lyrata"},
    "cactus": {"common": "Cactus", "scientific": "Cactaceae"},
    "opuntia": {"common": "Cactus", "scientific": "Opuntia"},
    "tomato": {"common": "Tomato", "scientific": "Solanum lycopersicum"},
    "apple": {"common": "Apple", "scientific": "Malus domestica"},
    "grape": {"common": "Grape", "scientific": "Vitis vinifera"},
    "potato": {"common": "Potato", "scientific": "Solanum tuberosum"},
    "peach": {"common": "Peach", "scientific": "Prunus persica"},
    "pepper_bell": {"common": "Bell Pepper", "scientific": "Capsicum annuum"},
    "corn_maize": {"common": "Corn", "scientific": "Zea mays"},
    "strawberry": {"common": "Strawberry", "scientific": "Fragaria × ananassa"},
    "blueberry": {"common": "Blueberry", "scientific": "Vaccinium corymbosum"},
    "cherry_including_sour": {"common": "Cherry", "scientific": "Prunus cerasus"},
    "orange": {"common": "Orange", "scientific": "Citrus × sinensis"},
    "raspberry": {"common": "Raspberry", "scientific": "Rubus idaeus"},
    "soybean": {"common": "Soybean", "scientific": "Glycine max"},
    "squash": {"common": "Squash", "scientific": "Cucurbita pepo"},
    "unknown_plant": {"common": "Houseplant", "scientific": "Unknown"},
}

UNSURE_STEP = CareStep(
    id="step-1",
    title="Take a clearer photo",
    detail=(
        "Frame the affected leaf in bright, even light. Fill the frame with the "
        "damaged area so the model can read spots, colour, and texture."
    ),
    order=1,
    source="Plant Habor Plant Doctor",
)

RECOVERY_TASKS = [
    (1, "Change topsoil", "Refresh the top 2 cm of mix so air can reach the roots."),
    (1, "Repot if roots are loose", "Only if the root ball is circling or smells sour."),
    (2, "Isolate it from bright light", "Move to bright shade while leaves recover."),
    (3, "Cut the yellow part of leaf", "Snip only fully yellow tissue with clean shears."),
    (7, "Evaluate soil dryness", "Check moisture at knuckle depth before watering."),
]


def _norm(text: str) -> str:
    return " ".join(
        text.lower().replace("_", " ").replace("(", " ").replace(")", " ").split()
    )


def _species_key(label: str) -> str:
    return label.lower().replace(" ", "_").replace(",", "").replace("(", "").replace(")", "")


@lru_cache(maxsize=1)
def accepted_rows() -> tuple[dict, ...]:
    if not KNOWLEDGE.exists():
        return ()
    rows: list[dict] = []
    for line in KNOWLEDGE.read_text().splitlines():
        if not line.strip():
            continue
        row = json.loads(line)
        if row.get("kind") != "cure":
            continue
        if not row.get("licence") or not row.get("source_url"):
            continue
        rows.append(row)
    return tuple(rows)


def knowledge_rows(disease_name: str) -> list[dict]:
    if not disease_name.strip() or _norm(disease_name) == "healthy":
        return []
    needle = _norm(disease_name)
    matched: list[dict] = []
    for row in accepted_rows():
        label = _norm(row.get("disease_name", ""))
        if needle not in label and label not in needle:
            continue
        matched.append(row)
    return matched


def sourced_steps(disease_name: str) -> list[dict]:
    steps = []
    for row in knowledge_rows(disease_name):
        steps.append(
            {
                "order": len(steps) + 1,
                "title": row.get("title", ""),
                "detail": row.get("detail", ""),
                "source_name": row.get("source_name", ""),
                "source_url": row.get("source_url", ""),
            }
        )
    return steps


def care_steps_for(disease_name: str) -> list[CareStep]:
    steps: list[CareStep] = []
    for index, row in enumerate(sourced_steps(disease_name), start=1):
        steps.append(
            CareStep(
                id=f"step-{index}",
                title=row["title"],
                detail=row["detail"],
                order=index,
                source=row.get("source_name") or None,
                source_url=row.get("source_url") or None,
            )
        )
    return steps


def protocol_days_for(disease_name: str, step_count: int) -> int:
    for row in knowledge_rows(disease_name):
        days = row.get("protocol_days")
        if isinstance(days, int) and days >= 3:
            return days
    return max(7, step_count * 2)


def schedule_recovery_tasks(steps: list[dict], total_days: int) -> list[dict]:
    """Spread curated steps across the protocol instead of finishing in one day."""
    count = len(steps)
    tasks: list[dict] = []
    for index, step in enumerate(steps):
        if count <= 1:
            day = 1
        else:
            day = 1 + int(round(index * (total_days - 1) / (count - 1)))
            day = min(max(day, 1), total_days)
        tasks.append(
            {
                "title": step.get("title", ""),
                "detail": step.get("detail", ""),
                "source_name": step.get("source_name", ""),
                "source_url": step.get("source_url", ""),
                "day": day,
            }
        )
    filled_days = {task["day"] for task in tasks}
    fallback = steps[0] if steps else {}
    for day in range(1, total_days + 1):
        if day in filled_days:
            continue
        tasks.append(
            {
                "title": "Scout and continue ongoing care",
                "detail": (
                    "Check new growth, keep airflow, and note whether symptoms "
                    "are slowing. Recovery is measured across days, not one fix."
                ),
                "source_name": fallback.get("source_name", "Plant Habor recovery protocol"),
                "source_url": fallback.get("source_url") or None,
                "day": day,
            }
        )
    tasks.sort(key=lambda task: (task["day"], task["title"]))
    return tasks


_GENERIC_SPECIES = {
    "",
    "plant",
    "plants",
    "unknown",
    "not plant",
    "not_plant",
    "houseplant",
    "this plant",
    "unknown_plant",
}


def lookup_species(label: str) -> dict:
    if not label or _norm(label) in _GENERIC_SPECIES or label in {"not_plant", "unknown_plant"}:
        return SPECIES["unknown_plant"]
    key = _species_key(label)
    if key in SPECIES:
        return SPECIES[key]
    for candidate, value in SPECIES.items():
        if candidate in key or key in candidate:
            return value
    pretty = label.replace("_", " ").strip()
    if _norm(pretty) in _GENERIC_SPECIES:
        return SPECIES["unknown_plant"]
    return {"common": pretty.title(), "scientific": pretty}


def lookup_disease(label: str) -> dict:
    if not label or _norm(label) in {"", "not sure yet"}:
        return {
            "name": "Not sure yet",
            "severity": "Needs a clearer photo",
            "summary": "Not sure yet. Take a clearer photo of the affected leaf.",
            "causes": [],
            "steps": [UNSURE_STEP],
            "sources": [],
            "protocol_days": 7,
        }
    key = label.lower().replace(" ", "_")
    if key in DISEASES:
        return DISEASES[key]
    if _norm(label) == "healthy":
        return DISEASES["healthy"]
    steps = care_steps_for(label)
    if not steps:
        steps = [
            CareStep(
                id="step-1",
                title="Follow sourced sanitation first",
                detail=(
                    "Remove badly affected leaves, improve airflow, and avoid wetting "
                    "foliage until a matching extension guide is confirmed."
                ),
                order=1,
                source="Plant Habor Plant Doctor",
            )
        ]
    return {
        "name": label,
        "severity": "Needs attention",
        "summary": description_for(label),
        "causes": [],
        "steps": steps,
        "sources": [step.source for step in steps if step.source],
        "protocol_days": protocol_days_for(label, len(steps)),
    }
