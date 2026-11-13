from __future__ import annotations

import asyncio
import logging
from datetime import UTC, datetime

from app.services.tasks.species_seed import STARTER, seed_species
from app.services.tasks.store import store, supabase_ready
from ingestion.care.merge import merge_facts
from ingestion.care.sources import collect, extension_page

log = logging.getLogger("plantpot.ingest")

EXTENSION_PAGES = {
    "epipremnum-aureum": (
        "https://www.missouribotanicalgarden.org/PlantFinder/PlantFinderDetails.aspx?kempercode=b611",
        "Missouri Botanical Garden",
    ),
}


async def _persist_supabase(row: dict) -> None:
    if supabase_ready() is False:
        return
    from app.config import settings
    from supabase import create_client

    client = create_client(settings.supabase_url, settings.supabase_service_role_key)
    client.table("species_care_profile").upsert(row).execute()


async def ingest_one(seed: dict) -> str:
    existing = store.get_species(seed["species_id"])
    if existing and existing.get("is_manual_override"):
        return f"skip override {seed['species_id']}"
    rows = await collect(seed["common_name"], seed["scientific_name"])
    page = EXTENSION_PAGES.get(seed["species_id"])
    if page:
        extra = await extension_page(page[0], page[1])
        if extra:
            rows.append(extra)
    merged = merge_facts(rows)
    payload = dict(seed)
    payload.update({k: v for k, v in merged.items() if v is not None})
    payload["scraped_at"] = datetime.now(UTC).isoformat()
    if existing:
        payload["is_manual_override"] = existing.get("is_manual_override", False)
    store.upsert_species(payload)
    try:
        await _persist_supabase(payload)
    except Exception as exc:
        log.warning("supabase upsert failed: %s", exc)
    return f"ok {seed['species_id']} sources={len(rows)}"


async def run_pipeline() -> str:
    seed_species(store)
    notes: list[str] = []
    for seed in STARTER:
        try:
            notes.append(await ingest_one(seed))
        except Exception as exc:
            log.warning("ingest failed %s: %s", seed["species_id"], exc)
            notes.append(f"fail {seed['species_id']}")
        await asyncio.sleep(0.4)
    return "; ".join(notes)


def main() -> None:
    logging.basicConfig(level=logging.INFO)
    print(asyncio.run(run_pipeline()))


if __name__ == "__main__":
    main()
