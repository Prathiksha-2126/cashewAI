"""
Gemini client initialisation.
Import `get_model` wherever you need to call Gemini.
"""

import os
import google.generativeai as genai
from dotenv import load_dotenv

load_dotenv()

_model_vision = None
_model_text = None


def _init():
    global _model_vision, _model_text
    api_key = os.getenv("GEMINI_API_KEY", "")
    if not api_key:
        print("⚠️  WARNING: GEMINI_API_KEY not set — fallback responses will be used")
        return
    genai.configure(api_key=api_key)
    # gemini-1.5-flash is faster and cheaper; swap to gemini-1.5-pro for better accuracy
    _model_vision = genai.GenerativeModel("gemini-2.5-flash")
    _model_text = genai.GenerativeModel("gemini-2.5-flash")
    
    print("✅  Gemini client initialised")


def get_vision_model():
    if _model_vision is None:
        _init()
    return _model_vision


def get_text_model():
    if _model_text is None:
        _init()
    return _model_text


# Initialise on import
_init()
