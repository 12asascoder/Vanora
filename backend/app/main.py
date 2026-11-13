from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.doctor import router as doctor_router
from app.api.identify import router as identify_router
from app.api.recommend import router as recommend_router
from app.api.tasks import router as tasks_router
from app.ml.inference import load_disease_model


@asynccontextmanager
async def lifespan(_app: FastAPI):
    load_disease_model()
    yield


app = FastAPI(
    title="Plant Pot Doctor API",
    version="1.1.0",
    description=(
        "Diagnose plants with a PlantVillage MobileNetV3 model, return sourced cure "
        "steps, and follow a protocol-day recovery plan."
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


@app.get("/")
async def root() -> dict[str, str]:
    return {"service": "plantpot-doctor", "docs": "/docs"}
