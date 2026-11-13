from __future__ import annotations

import asyncio
import json
from typing import Any

from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile

from app.schemas.identify import IdentifyFeedbackRequest, IdentifyResponse
from app.services import identify as svc
from app.services.auth import current_user

router = APIRouter()


@router.post("/v1/plants/identify", response_model=IdentifyResponse)
async def identify_plant(
    image: UploadFile = File(...),
    coreml_json: str | None = Form(default=None),
    user_id: str = Depends(current_user),
) -> IdentifyResponse:
    _ = user_id
    payload = await image.read()
    if not payload:
        raise HTTPException(status_code=400, detail="Please attach a plant photo.")
    coreml_hits: list[dict[str, Any]] | None = None
    if coreml_json:
        try:
            parsed = json.loads(coreml_json)
            if isinstance(parsed, list):
                coreml_hits = [row for row in parsed if isinstance(row, dict)]
        except json.JSONDecodeError as exc:
            raise HTTPException(status_code=400, detail="coreml_json must be valid JSON") from exc
    return await asyncio.to_thread(svc.run_identify, payload, coreml_hits=coreml_hits)


@router.post("/v1/plants/identify/feedback")
async def identify_feedback(
    body: IdentifyFeedbackRequest,
    user_id: str = Depends(current_user),
) -> dict[str, str]:
    path = svc.persist_feedback({**body.model_dump(), "user_id": user_id})
    return {"status": "saved", "path": path.name}
