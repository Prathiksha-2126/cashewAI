"""
POST /chat
Conversational AI farming advisor powered by Gemini 1.5 Pro.
Supports Konkani, Hindi, Marathi, and English.
Maintains conversation history within a session.

Flutter sends:
{
  "message": "Maka mhaka cashew plantacher kitem problem asa?",
  "language": "konkani",          (optional — auto-detected if not given)
  "conversation_history": [       (optional — for multi-turn conversation)
    {"role": "user", "content": "..."},
    {"role": "assistant", "content": "..."}
  ]
}
"""

import os
from fastapi import APIRouter
from pydantic import BaseModel
from typing import Optional, List

from utils.gemini_client import get_text_model
from utils.prompts import CHAT_SYSTEM_PROMPT
from fallback_responses.responses import (
    FALLBACK_CHAT,
    FALLBACK_CHAT_KONKANI,
    FALLBACK_CHAT_HINDI,
    FALLBACK_CHAT_ENGLISH,
)

router = APIRouter()


class ConversationTurn(BaseModel):
    role: str   # "user" or "assistant"
    content: str


class ChatRequest(BaseModel):
    message: str
    language: Optional[str] = "auto"
    conversation_history: Optional[List[ConversationTurn]] = []


def use_fallback() -> bool:
    return os.getenv("USE_FALLBACK", "false").lower() == "true"

def get_fallback_response(language: str) -> dict:
    """Return language-specific fallback response when Gemini quota is exceeded."""
    lang = (language or "konkani").lower()
    if lang == "hindi":
        return {**FALLBACK_CHAT_HINDI, "mode": "fallback"}
    elif lang == "english":
        return {**FALLBACK_CHAT_ENGLISH, "mode": "fallback"}
    else:
        return {**FALLBACK_CHAT_KONKANI, "mode": "fallback"}

def preprocess_language(message: str, language: str):
    """
    Forces Konkani mode when farmers type Marathi-style Konkani.
    """

    message_lower = message.lower()

    konkani_keywords = [
        "kaju",
        "kazu",
        "zadd",
        "paan",
        "favarni",
        "mati",
        "kitak",
        "rog",
        "havaman",
    ]

    marathi_like_words = [
        "झाड",
        "काजू",
        "पान",
        "काढणी",
        "म्हणजे",
    ]

    # If user selected Konkani manually
    if language == "konkani":
        return "konkani"

    # If message contains Konkani farming words
    for word in konkani_keywords:
        if word in message_lower:
            return "konkani"

    # If Marathi-style Devanagari appears
    for word in marathi_like_words:
        if word in message:
            return "konkani"

    return language
    
def build_prompt_with_history(
    system: str,
    history: List[ConversationTurn],
    current_message: str,
) -> str:
    """
    Build a single prompt string that includes conversation history.
    Gemini 1.5 Flash doesn't have a native chat session API in all
    SDK versions, so we embed history directly in the prompt.
    """
    parts = [system, "\n\n---\n\nCONVERSATION:\n"]
    for turn in history[-6:]:  # last 6 turns max to stay within token limits
        role_label = "Farmer" if turn.role == "user" else "CashewAI"
        parts.append(f"{role_label}: {turn.content}")
    parts.append(f"\nFarmer: {current_message}")
    parts.append("\nCashewAI:")
    return "\n".join(parts)


@router.post("")
async def chat(request: ChatRequest):
    """
    Multi-turn conversational advisor.
    Responds in the same language as the farmer's message.
    """

    # ── Fallback mode ──────────────────────────────────────────────────
    lang = (request.language or "auto").lower()
    if use_fallback() or get_text_model() is None:
        return get_fallback_response(lang)

    # ── Build prompt ───────────────────────────────────────────────────
    system_prompt = CHAT_SYSTEM_PROMPT
    lang = (request.language or "auto").lower()
    if lang == "konkani":
        system_prompt = (
            system_prompt
            + "\n\nKONKANI MODE OVERRIDE (STRICT):\n"
            + "- You MUST reply ONLY in Goan Konkani written in Roman script.\n"
            + "- Do NOT reply in Marathi or Hindi.\n"
            + "- Use short, spoken sentences that a Goan farmer would say.\n"
            + "- Avoid English spellings that look like English sentences; write naturally in Konkani Roman.\n"
        )
    elif lang == "hindi":
        system_prompt = (
            system_prompt
            + "\n\nHINDI MODE OVERRIDE (STRICT):\n"
            + "- You MUST reply ONLY in Hindi.\n"
            + "- Do NOT use Marathi or Konkani.\n"
            + "- Use simple farmer-friendly Hindi.\n"
        )
    elif lang == "english":
        system_prompt = (
            system_prompt
            + "\n\nENGLISH MODE OVERRIDE (STRICT):\n"
            + "- You MUST reply ONLY in English.\n"
            + "- Keep it simple and practical for a farmer.\n"
        )
    elif lang == "marathi":
        system_prompt = (
            system_prompt
            + "\n\nMARATHI MODE OVERRIDE (STRICT):\n"
            + "- You MUST reply ONLY in Marathi.\n"
            + "- Do NOT use Hindi or Konkani.\n"
            + "- Use simple farmer-friendly Marathi.\n"
        )

    prompt = build_prompt_with_history(
        system_prompt,
        request.conversation_history or [],
        request.message,
    )

    # ── Call Gemini ────────────────────────────────────────────────────
    try:
        model = get_text_model()
        response = model.generate_content(prompt)
        reply = response.text.strip()

    except Exception as e:
        print(f"Gemini chat error: {e}")
        # Return language-specific fallback when quota exceeded or other errors
        fallback = get_fallback_response(lang)
        return {**fallback, "error_detail": str(e)}

    # ── Build follow-up suggestions based on language ──────────────────
    if lang in ("konkani", "marathi"):
        suggestions = [
            "Khata kitem ghalchem?",
            "Harvest kennacha?",
            "Kide ximbaddneak kitem kaream?",
        ]
    elif lang == "hindi":
        suggestions = [
            "खाद कौन सी डालें?",
            "फसल कब काटें?",
            "कीट से कैसे बचाएं?",
        ]
    else:
        suggestions = [
            "How to use fertiliser?",
            "When to harvest?",
            "How to prevent pests?",
        ]

    return {
        "response": reply,
        "language_detected": request.language or "auto",
        "follow_up_suggestions": suggestions,
        "mode": "live",
        "powered_by": "Gemini 1.5 Pro",
    }
