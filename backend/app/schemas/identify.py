from pydantic import BaseModel, Field


class IdentifyHit(BaseModel):
    common_name: str
    scientific_name: str = ""
    confidence: float = 0
    source: str = "catalog"


class IdentifyResponse(BaseModel):
    hits: list[IdentifyHit] = Field(default_factory=list)
    source: str = "on-device"
