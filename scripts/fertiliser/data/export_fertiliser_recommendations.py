"""Export the fertiliser master workbook to the app's recommendation data, after validating it.

    python3 scripts/fertiliser/export_fertiliser_recommendations.py [path/to/Vanora-Fertiliser-Master.xlsx]

Needs openpyxl (pip install openpyxl). Default workbook: scripts/fertiliser/Vanora-Fertiliser-Master.xlsx.

Writes:
  PlantPot/Resources/fertiliser_recommendations.json   (bundled; read by FertiliserRecommendationData.swift)
  scripts/fertiliser/data/fertiliser_matches.csv
  scripts/fertiliser/data/fertiliser_plants.csv
  scripts/fertiliser/data/fertiliser_recipes.csv

Nothing is written if any check fails. Checks: every app recipe appears once in Fertilizers; every plant x
recipe pair appears exactly once in Matching; classifications are valid; Suitable and Conditional rows have a
need, a card reason and at least one plant-research source; every source ID exists; card texts fit the app;
garden record IDs exist in the app's plant data.
"""
import csv
import json
import re
import sys
from pathlib import Path

try:
    from openpyxl import load_workbook
except ImportError:
    sys.exit("openpyxl is required: pip install openpyxl")

ROOT = Path(__file__).resolve().parents[2]
APP = ROOT / "PlantPot"
RESOURCES = APP / "Resources"
RECIPE_DATA = APP / "PlantPot" / "Fertiliser" / "Data"
CATALOG_SWIFT = APP / "PlantPot" / "App" / "Model" / "PlantCatalog.swift"
OUT_JSON = RESOURCES / "fertiliser_recommendations.json"
OUT_CSV = Path(__file__).resolve().parent / "data"
DEFAULT_WORKBOOK = Path(__file__).resolve().parent / "Vanora-Fertiliser-Master.xlsx"

SCHEMA_VERSION = 1
CLASSIFICATIONS = {
    "Suitable": "suitable",
    "Conditional": "conditional",
    "Insufficient evidence": "insufficientEvidence",
    "Avoid": "avoid",
}
CARD_LIMIT = 80
GARDEN_KINDS = {"moneyPlant", "snakePlant", "tulsi", "tomato", "peaceLily", "aloeVera", "fern"}


def rows(workbook, name, required):
    if name not in workbook.sheetnames:
        raise SystemExit(f"Missing sheet: {name}")
    sheet = workbook[name]
    header = [str(c.value).strip() if c.value is not None else "" for c in sheet[1]]
    missing = [h for h in required if h not in header]
    if missing:
        raise SystemExit(f"Sheet {name} is missing columns: {', '.join(missing)}")
    out = []
    for values in sheet.iter_rows(min_row=2, values_only=True):
        if all(v in (None, "") for v in values):
            continue
        out.append({h: ("" if v is None else str(v).strip()) for h, v in zip(header, values)})
    return out


def app_recipe_ids():
    ids = []
    for path in sorted(RECIPE_DATA.glob("RecipeLibrary+*.swift")):
        text = path.read_text(encoding="utf-8")
        ids += re.findall(r"= RecipeRecord\(\s*\n\s*id:\s*\"([A-Za-z0-9]+)\"", text)
    return ids


def app_plant_ids():
    ids = set(re.findall(r'id:\s*"([a-z0-9-]+)",\s*kind:', CATALOG_SWIFT.read_text(encoding="utf-8")))
    seed = json.loads((RESOURCES / "recommendation_seed.json").read_text(encoding="utf-8"))
    records = next(v for v in seed.values() if isinstance(v, list)) if isinstance(seed, dict) else seed
    ids |= {r["id"] for r in records}
    ids |= {p["id"] for p in json.loads((RESOURCES / "purpose_plants.json").read_text(encoding="utf-8"))}
    return ids


def main():
    workbook_path = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_WORKBOOK
    if not workbook_path.exists():
        raise SystemExit(f"Workbook not found: {workbook_path}")
    wb = load_workbook(workbook_path, data_only=True)

    plants = rows(wb, "Plants", ["Plant ID", "Common Name", "Botanical Name", "Nutritional Requirements",
                                 "Relevant Nutrients", "Growth Stage Considerations", "Special Precautions",
                                 "Requirement vs Deficiency", "Edible", "Research References"])
    ferts = rows(wb, "Fertilizers", ["Fertilizer ID", "Recipe Name", "Preparation Type", "Product Group",
                                     "Shown in Recommended", "Ingredients", "Nutritional Composition",
                                     "Supported Nutrient Contributions", "Evidence", "Precautions", "Sources"])
    matches = rows(wb, "Matching", ["Plant ID", "Fertilizer ID", "Nutritional Need Addressed",
                                    "Nutrient Match Explanation", "Suitability Classification", "Evidence Level",
                                    "Source References", "Validation Status", "Card Reason", "Card Precaution"])
    records = rows(wb, "Plant Records", ["Record ID", "Plant ID"])
    kinds = rows(wb, "Legacy Kinds", ["Garden Plant Kind", "Plant ID"])
    sources = rows(wb, "Sources", ["Source ID", "Type", "Title", "URL"])

    errors = []
    plant_ids = [p["Plant ID"] for p in plants]
    fert_ids = [f["Fertilizer ID"] for f in ferts]
    source_ids = {s["Source ID"] for s in sources}
    research_ids = {s["Source ID"] for s in sources if s["Type"] == "Plant research"}

    for label, ids in (("Plant ID", plant_ids), ("Fertilizer ID", fert_ids)):
        dupes = sorted({i for i in ids if ids.count(i) > 1})
        if dupes:
            errors.append(f"Duplicate {label}: {', '.join(dupes)}")
    app_ids = app_recipe_ids()
    if sorted(app_ids) != sorted(fert_ids):
        errors.append(f"Fertilizers must list the app's {len(app_ids)} recipes exactly. "
                      f"Missing: {sorted(set(app_ids) - set(fert_ids))}; unknown: {sorted(set(fert_ids) - set(app_ids))}")

    seen = set()
    for index, m in enumerate(matches, start=2):
        where = f"Matching row {index} ({m['Plant ID']} x {m['Fertilizer ID']})"
        pair = (m["Plant ID"], m["Fertilizer ID"])
        if pair in seen:
            errors.append(f"{where}: duplicate pair")
        seen.add(pair)
        if m["Plant ID"] not in plant_ids:
            errors.append(f"{where}: unknown Plant ID")
        if m["Fertilizer ID"] not in fert_ids:
            errors.append(f"{where}: unknown Fertilizer ID")
        cls = m["Suitability Classification"]
        if cls not in CLASSIFICATIONS:
            errors.append(f"{where}: classification '{cls}' must be one of {', '.join(CLASSIFICATIONS)}")
            continue
        refs = [s.strip() for s in m["Source References"].split(";") if s.strip()]
        unknown = [s for s in refs if s not in source_ids]
        if unknown:
            errors.append(f"{where}: unknown source IDs {unknown}")
        if not m["Validation Status"]:
            errors.append(f"{where}: Validation Status is empty")
        if cls in ("Suitable", "Conditional"):
            if not m["Nutritional Need Addressed"] or m["Nutritional Need Addressed"] == "None verified":
                errors.append(f"{where}: {cls} needs a documented need")
            if not m["Card Reason"]:
                errors.append(f"{where}: {cls} needs a Card Reason")
            if not any(s in research_ids for s in refs):
                errors.append(f"{where}: {cls} needs at least one plant-research source")
        if cls == "Avoid" and not m["Card Reason"]:
            errors.append(f"{where}: Avoid needs a Card Reason")
        for column in ("Card Reason", "Card Precaution"):
            if len(m[column]) > CARD_LIMIT:
                errors.append(f"{where}: {column} is {len(m[column])} characters (limit {CARD_LIMIT})")
    expected = {(p, f) for p in plant_ids for f in fert_ids}
    if expected - seen:
        errors.append(f"Matching is missing {len(expected - seen)} plant x recipe pairs, "
                      f"for example {sorted(expected - seen)[:3]}")

    known_plants = app_plant_ids()
    record_ids = [r["Record ID"] for r in records]
    for r in records:
        if r["Plant ID"] not in plant_ids:
            errors.append(f"Plant Records: {r['Record ID']} points to unknown Plant ID {r['Plant ID']}")
        if r["Record ID"] not in known_plants:
            errors.append(f"Plant Records: {r['Record ID']} is not a plant ID in the app")
    dupes = sorted({i for i in record_ids if record_ids.count(i) > 1})
    if dupes:
        errors.append(f"Plant Records: duplicate Record IDs {dupes[:5]}")
    for k in kinds:
        if k["Garden Plant Kind"] not in GARDEN_KINDS or k["Plant ID"] not in plant_ids:
            errors.append(f"Legacy Kinds: invalid row {k}")

    if errors:
        print(f"Validation failed with {len(errors)} problem(s); nothing was written:")
        for e in errors:
            print(" -", e)
        raise SystemExit(1)

    shown = {f["Fertilizer ID"]: f["Shown in Recommended"].lower() == "yes" for f in ferts}
    payload = {
        "schemaVersion": SCHEMA_VERSION,
        "generatedFrom": workbook_path.name,
        "plants": [
            {"id": p["Plant ID"], "name": p["Common Name"], "botanicalName": p["Botanical Name"],
             "deficiencyNote": p["Requirement vs Deficiency"], "isEdible": p["Edible"].lower() == "yes"}
            for p in plants
        ],
        "recordIndex": {r["Record ID"]: r["Plant ID"] for r in records},
        "kindIndex": {k["Garden Plant Kind"]: k["Plant ID"] for k in kinds},
        "matches": [
            {"plantID": m["Plant ID"], "fertiliserID": m["Fertilizer ID"],
             "classification": CLASSIFICATIONS[m["Suitability Classification"]],
             "need": m["Nutritional Need Addressed"], "cardReason": m["Card Reason"],
             "cardPrecaution": m["Card Precaution"], "evidenceLevel": m["Evidence Level"],
             "sourceIDs": [s.strip() for s in m["Source References"].split(";") if s.strip()],
             "showInRecommended": shown[m["Fertilizer ID"]], "validationStatus": m["Validation Status"]}
            for m in matches
        ],
    }
    OUT_JSON.write_text(json.dumps(payload, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")

    OUT_CSV.mkdir(parents=True, exist_ok=True)
    for name, table in (("fertiliser_matches.csv", matches), ("fertiliser_plants.csv", plants),
                        ("fertiliser_recipes.csv", ferts)):
        with open(OUT_CSV / name, "w", newline="", encoding="utf-8") as handle:
            writer = csv.DictWriter(handle, fieldnames=list(table[0].keys()))
            writer.writeheader()
            writer.writerows(table)

    counts = {}
    for m in matches:
        counts[m["Suitability Classification"]] = counts.get(m["Suitability Classification"], 0) + 1
    print(f"Exported {len(plants)} plants, {len(ferts)} recipes, {len(matches)} matches, "
          f"{len(records)} garden records. {counts}")


if __name__ == "__main__":
    main()
