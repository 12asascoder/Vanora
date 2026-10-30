import asyncio

from fastapi import APIRouter, Depends, File, HTTPException, UploadFile

from app.schemas.identify import IdentifyResponse
from app.services import identify as svc
from app.services.auth import current_user

router = APIRouter()


@router.post("/v1/plants/identify", response_model=IdentifyResponse)
async def identify_plant(
    image: UploadFile = File(...),
    user_id: str = Depends(current_user),
) -> IdentifyResponse:
    _ = user_id
    payload = await image.read()
    if not payload:
        raise HTTPException(status_code=400, detail="Please attach a plant photo.")
    return await asyncio.to_thread(svc.run_identify, payload)
