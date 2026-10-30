from __future__ import annotations

import hashlib
import json
from pathlib import Path

import httpx

CACHE = Path(__file__).resolve().parents[2] / "data" / "ingest_cache"
CACHE.mkdir(parents=True, exist_ok=True)


def _path(url: str) -> Path:
    digest = hashlib.sha256(url.encode()).hexdigest()
    return CACHE / f"{digest}.json"


async def get_json(url: str, user_agent: str, params: dict | None = None) -> dict | list:
    cached = _path(url + json.dumps(params or {}, sort_keys=True))
    if cached.exists():
        return json.loads(cached.read_text())
    headers = {"User-Agent": user_agent, "Accept": "application/json"}
    async with httpx.AsyncClient(timeout=20.0, follow_redirects=True) as client:
        response = await client.get(url, headers=headers, params=params)
        response.raise_for_status()
        payload = response.json()
    cached.write_text(json.dumps(payload))
    return payload


async def get_text(url: str, user_agent: str) -> str:
    cached = _path(url + ":text")
    if cached.exists():
        return json.loads(cached.read_text())["body"]
    headers = {"User-Agent": user_agent, "Accept": "text/html,text/plain"}
    async with httpx.AsyncClient(timeout=20.0, follow_redirects=True) as client:
        response = await client.get(url, headers=headers)
        response.raise_for_status()
        body = response.text
    cached.write_text(json.dumps({"body": body}))
    return body
