from fastapi import Depends, Header, HTTPException
from jwt import InvalidTokenError, decode

from app.config import settings


async def current_user(
    authorization: str | None = Header(default=None),
) -> str:
    if authorization and authorization.lower().startswith("bearer "):
        token = authorization.split(" ", 1)[1]
        try:
            payload = decode(
                token,
                settings.supabase_jwt_secret,
                algorithms=["HS256"],
                options={"verify_aud": False},
            )
            user_id = payload.get("sub")
            if isinstance(user_id, str) and user_id:
                return user_id
        except InvalidTokenError:
            if settings.allow_anonymous is False:
                raise HTTPException(status_code=401, detail="Invalid sign-in token.") from None
            return f"anon-{token[-8:]}"
        return "anonymous"
    if settings.allow_anonymous:
        return "anonymous"
    raise HTTPException(status_code=401, detail="Please sign in to use Plant Doctor.")


UserId = Depends(current_user)
