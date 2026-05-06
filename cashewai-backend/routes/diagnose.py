"""
POST /diagnose
Accepts a cashew plant image, calls Gemini Vision, returns disease analysis.

Flutter calls this with multipart/form-data:
  - file: image (jpg/png)
  - language: "konkani" | "hindi" | "english" (optional, default english)
"""

import os
import json
import re
from fastapi import APIRouter, UploadFile, File, Form, HTTPException
from PIL import Image
import io

from utils.gemini_client import get_vision_model
from utils.prompts import DISEASE_DETECTION_PROMPT
from fallback_responses.responses import FALLBACK_DIAGNOSE

router = APIRouter()

MAX_IMAGE_SIZE_MB = 10
ALLOWED_TYPES = {"image/jpeg", "image/png", "image/webp", "image/jpg", "application/octet-stream"}


def _guess_mime_type(file: UploadFile) -> str:
    """Best-effort mime type for clients that send generic/octet-stream."""
    ct = (file.content_type or "").lower().strip()
    if ct == "image/jpg":
        return "image/jpeg"
    if ct in {"image/jpeg", "image/png", "image/webp"}:
        return ct

    filename = (file.filename or "").lower()
    if filename.endswith(".jpg") or filename.endswith(".jpeg"):
        return "image/jpeg"
    if filename.endswith(".png"):
        return "image/png"
    if filename.endswith(".webp"):
        return "image/webp"
    return ct


def use_fallback() -> bool:
    return os.getenv("USE_FALLBACK", "false").lower() == "true"


def resize_image_if_needed(image_bytes: bytes, max_px: int = 1024) -> bytes:
    """Resize large images to reduce API cost and latency."""
    img = Image.open(io.BytesIO(image_bytes))
    if max(img.size) > max_px:
        img.thumbnail((max_px, max_px), Image.LANCZOS)
        buf = io.BytesIO()
        fmt = img.format or "JPEG"
        img.save(buf, format=fmt)
        return buf.getvalue()
    return image_bytes


def parse_gemini_json(text: str) -> dict:
    """Extract JSON from Gemini response, handling markdown code blocks."""
    # Strip markdown fences if present
    text = re.sub(r"```(?:json)?", "", text).strip()
    # Find first { ... } block
    match = re.search(r"\{.*\}", text, re.DOTALL)
    if match:
        return json.loads(match.group())
    raise ValueError("No JSON found in Gemini response")


@router.post("")
async def diagnose_crop(
    file: UploadFile = File(...),
    language: str = Form(default="english"),
):
    """
    Analyse a cashew plant photo for diseases and pests.

    Returns JSON with disease name, severity, confidence, treatment steps
    in English and Konkani.
    """

    # ── Fallback mode ──────────────────────────────────────────────────
    if use_fallback() or get_vision_model() is None:
        return {**FALLBACK_DIAGNOSE, "mode": "fallback"}

    # ── Validate file ──────────────────────────────────────────────────
    mime_type = _guess_mime_type(file)
    if mime_type not in {"image/jpeg", "image/png", "image/webp"}:
        raise HTTPException(
            status_code=400,
            detail=f"Invalid file type '{file.content_type}'. Send JPG, PNG, or WEBP.",
        )

    image_bytes = await file.read()
    size_mb = len(image_bytes) / (1024 * 1024)
    if size_mb > MAX_IMAGE_SIZE_MB:
        raise HTTPException(
            status_code=400,
            detail=f"Image too large ({size_mb:.1f}MB). Maximum is {MAX_IMAGE_SIZE_MB}MB.",
        )

    # ── Resize if needed ───────────────────────────────────────────────
    image_bytes = resize_image_if_needed(image_bytes)

    # ── Call Gemini Vision ─────────────────────────────────────────────
    try:
        model = get_vision_model()
        img_part = {"mime_type": mime_type, "data": image_bytes}

        prompt = DISEASE_DETECTION_PROMPT
        if language.lower() in ("konkani", "marathi"):
            prompt += "\n\nIMPORTANT: Make treatment_konkani steps in Konkani/Marathi language."

        response = model.generate_content([prompt, img_part])
        result_text = response.text

    except Exception as e:
        # If Gemini fails, return fallback rather than crashing
        print(f"Gemini Vision error: {e}")
        return {**FALLBACK_DIAGNOSE, "mode": "fallback", "error_detail": str(e)}

    # ── Parse response ─────────────────────────────────────────────────
    try:
        result = parse_gemini_json(result_text)
        result["mode"] = "live"
        result["powered_by"] = "Gemini Vision AI"
        return result
    except (json.JSONDecodeError, ValueError) as e:
        # Gemini returned unexpected format — use fallback
        print(f"JSON parse error: {e}\nRaw: {result_text[:200]}")
        return {**FALLBACK_DIAGNOSE, "mode": "fallback", "raw_response": result_text}
