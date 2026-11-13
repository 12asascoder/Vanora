from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any, Protocol


@dataclass
class IdentifyCandidate:
    common_name: str
    scientific_name: str = ""
    confidence: float = 0.0
    source_id: str = ""
    lookalike_risk: bool = False
    raw: dict[str, Any] = field(default_factory=dict)


class SourceAdapter(Protocol):
    source_id: str

    def available(self) -> bool: ...


class IdentifyProvider(Protocol):
    source_id: str

    def available(self) -> bool: ...

    def identify(self, image: bytes) -> list[IdentifyCandidate]: ...
