"""Pull species names and care pages, and keep a row only when it has a URL and a licence.

Rows that do not state a licence are written to rejected.jsonl and are not used.
"""

from __future__ import annotations

import json
import re
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "data" / "knowledge"
LICENCE_MARKERS = (
    "creative commons",
    "cc by",
    "cc-by",
    "public domain",
    "cc0",
)


def fetch(url: str) -> str:
    request = urllib.request.Request(url, headers={"User-Agent": "SproutsResearch"})
    context = None
    try:
        import certifi
        import ssl

        context = ssl.create_default_context(cafile=certifi.where())
    except ImportError:
        context = None
    with urllib.request.urlopen(request, timeout=30, context=context) as response:
        return response.read().decode("utf-8", errors="replace")


def licence_in(text: str) -> str:
    # A licence counts only when the page marks a link as the licence.
    pattern = r"rel=[\"']license[\"'][^>]*href=[\"']([^\"']+)[\"']|href=[\"']([^\"']+)[\"'][^>]*rel=[\"']license[\"']"
    for first, second in re.findall(pattern, text, flags=re.IGNORECASE):
        link = first or second
        lowered = link.lower()
        for marker in LICENCE_MARKERS:
            if marker.replace(" ", "") in lowered.replace(" ", "") or marker in lowered:
                return link
        if "creativecommons.org" in lowered or "publicdomain" in lowered:
            return link
    return ""


# These strings are only search keys. A row is kept when GBIF returns an exact Plantae match.
HOST_QUERIES = {
    "Apple": "Malus domestica",
    "Blueberry": "Vaccinium corymbosum",
    "Cherry (including sour)": "Prunus cerasus",
    "Corn (maize)": "Zea mays",
    "Grape": "Vitis vinifera",
    "Orange": "Citrus sinensis",
    "Peach": "Prunus persica",
    "Pepper, bell": "Capsicum annuum",
    "Potato": "Solanum tuberosum",
    "Raspberry": "Rubus idaeus",
    "Soybean": "Glycine max",
    "Squash": "Cucurbita pepo",
    "Strawberry": "Fragaria ananassa",
    "Tomato": "Solanum lycopersicum",
}


def gbif_species(name: str) -> dict | None:
    query_name = HOST_QUERIES.get(name)
    if not query_name:
        return None
    query = urllib.parse.urlencode({"name": query_name, "kingdom": "Plantae"})
    match = json.loads(fetch(f"https://api.gbif.org/v1/species/match?{query}"))
    if match.get("matchType") != "EXACT" or match.get("kingdom") != "Plantae":
        return None
    usage_key = match.get("usageKey")
    if not usage_key:
        return None
    species = json.loads(fetch(f"https://api.gbif.org/v1/species/{usage_key}"))
    dataset_key = species.get("datasetKey")
    if not dataset_key:
        return None
    dataset = json.loads(fetch(f"https://api.gbif.org/v1/dataset/{dataset_key}"))
    licence = dataset.get("license") or ""
    if not licence:
        return None
    return {
        "kind": "species",
        "scientific_name": match.get("scientificName", ""),
        "common_name": name,
        "source_name": "GBIF Backbone Taxonomy",
        "source_url": f"https://www.gbif.org/species/{usage_key}",
        "licence": licence,
    }


def page_row(url: str, source_name: str, title: str) -> dict | None:
    try:
        body = fetch(url)
    except Exception as error:
        return {"rejected": True, "url": url, "reason": str(error)}
    licence = licence_in(body)
    if not licence:
        return {"rejected": True, "url": url, "reason": "no licence on the page"}
    text = re.sub(r"<[^>]+>", " ", body)
    text = re.sub(r"\s+", " ", text).strip()
    if len(text) < 80:
        return {"rejected": True, "url": url, "reason": "page had no usable text"}
    return {
        "kind": "page",
        "title": title,
        "excerpt": text[:400],
        "source_name": source_name,
        "source_url": url,
        "licence": licence,
    }


def hosts_from_manifest() -> list[str]:
    manifest = ROOT / "data" / "ready" / "disease_manifest.json"
    if not manifest.exists():
        return []
    classes = json.loads(manifest.read_text()).get("classes", [])
    hosts = []
    for name in classes:
        host = name.split("___")[0].replace("_", " ")
        if host not in hosts:
            hosts.append(host)
    return hosts


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    accepted = []
    rejected = []
    for host in hosts_from_manifest():
        try:
            row = gbif_species(host)
        except Exception as error:
            rejected.append({"name": host, "reason": str(error)})
            continue
        if row is None:
            rejected.append({"name": host, "reason": "GBIF row had no licence"})
        else:
            accepted.append(row)
    pages = [
        ("https://plants.usda.gov", "USDA PLANTS", "USDA PLANTS home"),
        ("https://powo.science.kew.org", "Kew POWO", "Kew Plants of the World Online"),
        ("https://gd.eppo.int", "EPPO", "EPPO Global Database"),
        ("https://www.cabidigitallibrary.org/product/qc", "CABI", "CABI Compendium"),
        ("https://ipm.ucanr.edu", "UC IPM", "UC IPM"),
        ("https://agritech.tnau.ac.in", "TNAU", "TNAU Agritech"),
        ("https://www.rhs.org.uk/plants", "RHS", "RHS plants"),
        ("https://www.missouribotanicalgarden.org/plantfinder", "Missouri Botanical Garden", "Plant Finder"),
    ]
    for url, source_name, title in pages:
        row = page_row(url, source_name, title)
        if row is None:
            continue
        if row.get("rejected"):
            rejected.append(row)
        else:
            accepted.append(row)
    (OUT / "accepted.jsonl").write_text("".join(json.dumps(row) + "\n" for row in accepted))
    (OUT / "rejected.jsonl").write_text("".join(json.dumps(row) + "\n" for row in rejected))
    print(f"accepted {len(accepted)} rejected {len(rejected)}")


if __name__ == "__main__":
    main()
