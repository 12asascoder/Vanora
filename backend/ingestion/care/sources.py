from __future__ import annotations

import asyncio
import logging
from typing import Any

from app.config import settings
from ingestion.care.http import get_json, get_text
from ingestion.care.normalise import facts_from_text
from ingestion.care.robots import allowed

log = logging.getLogger("plantpot.ingest")
AGENT = settings.ingest_user_agent


async def wikidata(scientific: str) -> dict[str, Any] | None:
    safe = scientific.replace('"', "")
    query = (
        "SELECT ?item ?itemLabel WHERE { "
        f'?item wdt:P225 "{safe}" . '
        "SERVICE wikibase:label { bd:serviceParam wikibase:language \"en\". } } LIMIT 1"
    )
    url = "https://query.wikidata.org/sparql"
    try:
        payload = await get_json(
            url,
            AGENT,
            {"format": "json", "query": query},
        )
    except Exception as exc:
        log.warning("wikidata failed for %s: %s", scientific, exc)
        return None
    bindings = payload.get("results", {}).get("bindings", [])
    if not bindings:
        return None
    item = bindings[0]
    return {
        "source_name": "Wikidata",
        "source_url": item.get("item", {}).get("value", url),
        "confidence": 0.55,
        "scientific_name": scientific,
        "common_name": item.get("itemLabel", {}).get("value"),
    }


async def wikipedia(name: str) -> dict[str, Any] | None:
    slug = name.replace(" ", "_")
    url = f"https://en.wikipedia.org/api/rest_v1/page/summary/{slug}"
    try:
        payload = await get_json(url, AGENT)
    except Exception as exc:
        log.warning("wikipedia failed for %s: %s", name, exc)
        return None
    extract = str(payload.get("extract") or "")
    facts = facts_from_text(
        extract,
        "Wikipedia",
        payload.get("content_urls", {}).get("desktop", {}).get("page") or url,
        0.5,
    )
    return facts if len(facts) > 3 else facts


async def gbif(scientific: str) -> dict[str, Any] | None:
    url = "https://api.gbif.org/v1/species/match"
    try:
        payload = await get_json(url, AGENT, {"name": scientific})
    except Exception as exc:
        log.warning("gbif failed for %s: %s", scientific, exc)
        return None
    if payload.get("matchType") == "NONE":
        return None
    return {
        "source_name": "GBIF",
        "source_url": f"https://www.gbif.org/species/{payload.get('usageKey', '')}",
        "confidence": 0.6,
        "scientific_name": payload.get("scientificName") or scientific,
        "common_name": payload.get("canonicalName"),
    }


async def openfarm(name: str) -> dict[str, Any] | None:
    url = "https://openfarm.cc/api/v1/crops"
    try:
        payload = await get_json(url, AGENT, {"filter": name})
    except Exception as exc:
        log.warning("openfarm failed for %s: %s", name, exc)
        return None
    data = payload.get("data") or []
    if not data:
        return None
    attrs = data[0].get("attributes") or {}
    description = " ".join(
        str(attrs.get(key) or "")
        for key in ("description", "sun_requirements", "sowing_method")
    )
    facts = facts_from_text(
        description,
        "OpenFarm",
        f"https://openfarm.cc/en/crops/{attrs.get('slug', '')}",
        0.55,
    )
    if attrs.get("sun_requirements"):
        extra = facts_from_text(
            str(attrs["sun_requirements"]),
            "OpenFarm",
            facts["source_url"],
            0.55,
        )
        facts.update({k: v for k, v in extra.items() if k not in {"source_name"}})
    return facts


async def kew(scientific: str) -> dict[str, Any] | None:
    url = "https://powo.science.kew.org/api/2/search"
    try:
        payload = await get_json(url, AGENT, {"q": scientific, "perPage": 1})
    except Exception as exc:
        log.warning("kew failed for %s: %s", scientific, exc)
        return None
    results = payload.get("results") or []
    if not results:
        return None
    row = results[0]
    return {
        "source_name": "Kew Plants of the World",
        "source_url": f"https://powo.science.kew.org{row.get('url', '')}",
        "confidence": 0.62,
        "scientific_name": row.get("name") or scientific,
        "common_name": (row.get("synonymOf") or {}).get("name"),
    }


async def perenual(name: str) -> dict[str, Any] | None:
    if not settings.perenual_api_key:
        return None
    url = "https://perenual.com/api/v2/species-list"
    try:
        payload = await get_json(
            url,
            AGENT,
            {"key": settings.perenual_api_key, "q": name},
        )
    except Exception as exc:
        log.warning("perenual failed for %s: %s", name, exc)
        return None
    data = payload.get("data") or []
    if not data:
        return None
    row = data[0]
    watering = str(row.get("watering") or "")
    sunlight = " ".join(row.get("sunlight") or [])
    facts = facts_from_text(
        f"{watering} {sunlight}",
        "Perenual",
        "https://perenual.com/",
        0.7,
    )
    return facts


async def trefle(scientific: str) -> dict[str, Any] | None:
    if not settings.trefle_api_key:
        return None
    url = "https://trefle.io/api/v1/species"
    try:
        payload = await get_json(
            url,
            AGENT,
            {"token": settings.trefle_api_key, "q": scientific},
        )
    except Exception as exc:
        log.warning("trefle failed for %s: %s", scientific, exc)
        return None
    data = payload.get("data") or []
    if not data:
        return None
    row = data[0]
    return {
        "source_name": "Trefle",
        "source_url": f"https://trefle.io/species/{row.get('slug', '')}",
        "confidence": 0.68,
        "scientific_name": row.get("scientific_name") or scientific,
        "min_temp_c": row.get("minimum_temperature_deg_c"),
        "max_temp_c": row.get("maximum_temperature_deg_c"),
    }


async def extension_page(url: str, source_name: str) -> dict[str, Any] | None:
    ok, delay = await allowed(url, AGENT)
    if ok is False:
        log.info("skip %s, robots.txt forbids fetching", url)
        return None
    await asyncio.sleep(delay)
    try:
        body = await get_text(url, AGENT)
    except Exception as exc:
        log.warning("extension fetch failed %s: %s", url, exc)
        return None
    return facts_from_text(body[:4000], source_name, url, 0.6)


async def collect(name: str, scientific: str) -> list[dict[str, Any]]:
    jobs = [
        wikidata(scientific),
        wikipedia(scientific or name),
        gbif(scientific or name),
        openfarm(name),
        kew(scientific or name),
        perenual(name),
        trefle(scientific or name),
    ]
    results = await asyncio.gather(*jobs, return_exceptions=True)
    rows: list[dict[str, Any]] = []
    for item in results:
        if isinstance(item, dict) and item:
            rows.append(item)
    return rows
