from fastapi import APIRouter
import os

router = APIRouter()


@router.get("/health")
async def health():
    gemini_configured = bool(
        os.getenv("GEMINI_API_KEY", "") and
        os.getenv("GEMINI_API_KEY") != "your_gemini_api_key_here"
    )
    return {
        "status": "ok",
        "gemini_configured": gemini_configured,
        "fallback_mode": os.getenv("USE_FALLBACK", "false").lower() == "true",
        "team": "GreenSynapse",
        "project": "CashewAI",
    }
