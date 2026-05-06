"""
CashewAI Backend — Team GreenSynapse
FastAPI server with 3 core AI endpoints:
  POST /diagnose     — Gemini Vision disease detection
  GET  /pest-alert   — Weather-based pest outbreak prediction
  POST /chat         — Gemini conversational advisor (Konkani/Hindi/English)
"""

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
import uvicorn

from routes.diagnose import router as diagnose_router
from routes.pest_alert import router as pest_alert_router
from routes.chat import router as chat_router
from routes.health import router as health_router
from routes.weather import router as weather_router


@asynccontextmanager
async def lifespan(app: FastAPI):
    print("🌱 CashewAI Backend starting up...")
    yield
    print("🌱 CashewAI Backend shutting down...")


app = FastAPI(
    title="CashewAI Backend",
    description="AI-powered farming assistant for Goa's cashew farmers",
    version="1.0.0",
    lifespan=lifespan,
)

# Allow Flutter app to call this backend from any origin
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Register all route modules
app.include_router(health_router, tags=["Health"])
app.include_router(diagnose_router, prefix="/diagnose", tags=["Disease Detection"])
app.include_router(pest_alert_router, prefix="/pest-alert", tags=["Pest Alerts"])
app.include_router(chat_router, prefix="/chat", tags=["AI Advisor"])
app.include_router(weather_router, prefix="/weather", tags=["Weather"])


@app.get("/")
async def root():
    return {
        "app": "CashewAI",
        "team": "GreenSynapse",
        "event": "GDG Goa Agrithon 2026",
        "status": "running",
        "endpoints": {
            "disease_detection": "POST /diagnose",
            "pest_alert": "GET /pest-alert?lat=15.4&lon=74.0&region=Ponda",
            "ai_chat": "POST /chat",
            "health": "GET /health",
        },
    }


if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
