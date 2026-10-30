from __future__ import annotations

from urllib.parse import urlparse
from urllib.robotparser import RobotFileParser

from ingestion.care.http import get_text

_PARSERS: dict[str, RobotFileParser] = {}


async def allowed(url: str, user_agent: str) -> tuple[bool, float]:
    parts = urlparse(url)
    origin = f"{parts.scheme}://{parts.netloc}"
    robots_url = origin + "/robots.txt"
    parser = _PARSERS.get(origin)
    if parser is None:
        parser = RobotFileParser()
        parser.set_url(robots_url)
        try:
            body = await get_text(robots_url, user_agent)
            parser.parse(body.splitlines())
        except Exception:
            parser.parse([])
        _PARSERS[origin] = parser
    delay = parser.crawl_delay(user_agent) or parser.crawl_delay("*") or 1.0
    return parser.can_fetch(user_agent, url), float(delay)
