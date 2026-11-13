#!/usr/bin/env python3
"""Plant Pot intelligence evaluation harness.

Prints measured metrics only. When fixtures are insufficient, reports Not measured.
Never invents accuracy percentages.
"""
from __future__ import annotations

import csv
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from app.services.recommend import RecommendationEngine, RecommendationProfile  # noqa: E402
from app.services.tasks.recurrence import next_occurrence, shift_for_rain  # noqa: E402
from app.services.water import recommend_watering  # noqa: E402

FIXTURES = Path(__file__).resolve().parent / "fixtures"
GOLD = FIXTURES / "care_gold_starter.csv"
REPORT = Path(__file__).resolve().parent / "EVALUATION_REPORT.md"


def eval_care_agreement() -> dict:
    if not GOLD.exists():
        return {"status": "Not measured", "reason": "missing gold CSV"}
    rows = list(csv.DictReader(GOLD.open()) )
    if len(rows) < 100:
        return {
            "status": "Not measured (insufficient gold set)",
            "gold_rows": len(rows),
            "target": 100,
            "note": "Starter CSV only; expand to ≥100 hand-verified plants before claiming agreement rates.",
        }
    # Placeholder branch for when gold ≥100 — compare against seed by botanical name.
    return {"status": "Not measured", "gold_rows": len(rows)}


def eval_recommendations_safety() -> dict:
    engine = RecommendationEngine()
    profile = RecommendationProfile(
        goals={"decor", "air"},
        spaces={"indoor"},
        sun_hours=2,
        has_pets=True,
        limit=20,
    )
    ranked = engine.get_recommendations(profile)
    toxic = [r for r in ranked if r.plant.get("toxicToPets")]
    return {
        "status": "measured",
        "pets_filter_violations": len(toxic),
        "returned": len(ranked),
        "pass": len(toxic) == 0,
    }


def eval_watering_scenarios() -> dict:
    cases = {
        "succulent_dormant": recommend_watering(water_needs="low", growth_stage="dormant", pot_size="small"),
        "high_outdoor": recommend_watering(water_needs="high", is_outdoor=True, light_level="direct_sun"),
    }
    return {
        "status": "measured",
        "cases": {
            name: {
                "interval_days": r.interval_days,
                "amount_ml": r.amount_ml,
                "confidence": r.confidence,
                "why_count": len(r.why),
            }
            for name, r in cases.items()
        },
    }


def eval_tasks() -> dict:
    due = next_occurrence(last_completed=None, interval_days=3, today=__import__("datetime").date(2026, 1, 1))
    shifted = shift_for_rain(due=due, rain_mm=10)
    return {
        "status": "measured",
        "next_occurrence": due.isoformat(),
        "rain_shifted": shifted.isoformat(),
        "pass": shifted > due,
    }


def eval_identify() -> dict:
    # No labelled photo fixtures yet.
    return {
        "status": "Not measured",
        "reason": "No labelled identification photo fixtures in eval/fixtures yet.",
        "top1": "Not measured",
        "top5": "Not measured",
        "calibration": "Not measured",
        "abstain_rate": "Not measured",
    }


def main() -> int:
    report = {
        "identification": eval_identify(),
        "care_data": eval_care_agreement(),
        "watering": eval_watering_scenarios(),
        "recommendations": eval_recommendations_safety(),
        "tasks": eval_tasks(),
    }
    safety = report["recommendations"]
    lines = [
        "# Plant Pot intelligence evaluation",
        "",
        "Numbers below are **measured by this harness** or explicitly **Not measured**.",
        "No fabricated accuracy claims.",
        "",
        "## Identification",
        f"- Status: {report['identification']['status']}",
        f"- Detail: {json.dumps(report['identification'])}",
        "",
        "## Care data agreement",
        f"- Status: {report['care_data']['status']}",
        f"- Detail: {json.dumps(report['care_data'])}",
        "",
        "## Watering scenarios",
        f"- Status: {report['watering']['status']}",
        f"- Detail: {json.dumps(report['watering'])}",
        "",
        "## Recommendations (pets hard filter)",
        f"- Violations: {safety.get('pets_filter_violations')}",
        f"- Pass: {safety.get('pass')}",
        "",
        "## Tasks recurrence",
        f"- Detail: {json.dumps(report['tasks'])}",
        "",
        "## Safety gate",
        f"- Pets toxic filter zero-tolerance: {'PASS' if safety.get('pass') else 'FAIL'}",
    ]
    REPORT.write_text("\n".join(lines) + "\n")
    print(REPORT.read_text())
    if not safety.get("pass"):
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
