from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.doctor import router as doctor_router
from app.api.identify import router as identify_router
from app.api.location import router as location_router
from app.api.meta import router as meta_router
from app.api.recommend import router as recommend_router
from app.api.tasks import router as tasks_router
from app.api.water import router as water_router
from app.ml.inference import load_disease_model


@asynccontextmanager
async def lifespan(_app: FastAPI):
    load_disease_model()
    yield


app = FastAPI(
    title="Plant Pot API",
    version="1.2.0",
    description=(
        "Plant Pot doctor, identification, watering, recommendations, tasks, and climate helpers. "
        "Recommendations include confidence, explanations, and sources."
    ),
    lifespan=lifespan,
)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(doctor_router)
app.include_router(identify_router)
app.include_router(recommend_router)
app.include_router(tasks_router)
app.include_router(water_router)
app.include_router(location_router)
app.include_router(meta_router)


@app.get("/")
async def root() -> dict[str, str]:
    return {"service": "plantpot-doctor", "docs": "/docs"}
