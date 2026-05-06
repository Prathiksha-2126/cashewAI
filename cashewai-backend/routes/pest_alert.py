"""
GET /pest-alert?region=Ponda
  or
GET /pest-alert?lat=15.40&lon=74.01

Fetches real-time weather from Open-Meteo (free, no key needed),
applies agronomic rules, returns pest risk levels for that location.

Flutter passes either a region name (taluka) or raw GPS coordinates.
"""

import os
from fastapi import APIRouter, Query
from typing import Optional

from utils.pest_engine import (
    get_weather,
    calculate_pest_risks,
    get_overall_risk,
    get_region_coords,
    GOA_TALUKAS,
)
from fallback_responses.responses import FALLBACK_PEST_ALERT

router = APIRouter()


def use_fallback() -> bool:
    return os.getenv("USE_FALLBACK", "false").lower() == "true"


@router.get("")
async def get_pest_alert(
    region: Optional[str] = Query(
        default=None,
        description="Goa taluka name e.g. Ponda, Mapusa, Margao",
    ),
    lat: Optional[float] = Query(default=None, description="Latitude"),
    lon: Optional[float] = Query(default=None, description="Longitude"),
):
    """
    Returns pest outbreak risk for a location in Goa.

    Uses Open-Meteo weather API + ICAR agronomic rules.
    No API key required for weather data.
    """

    # ── Fallback mode ──────────────────────────────────────────────────
    if use_fallback():
        if region:
            FALLBACK_PEST_ALERT["region"] = region
        return {**FALLBACK_PEST_ALERT, "mode": "fallback"}

    # ── Resolve coordinates ────────────────────────────────────────────
    if lat is not None and lon is not None:
        coords = (lat, lon)
        region_name = region or f"{lat:.2f}, {lon:.2f}"
    elif region:
        coords = get_region_coords(region)
        region_name = region
    else:
        # Default to Ponda
        coords = get_region_coords("Ponda")
        region_name = "Ponda"

    # ── Fetch weather ──────────────────────────────────────────────────
    try:
        weather = await get_weather(coords[0], coords[1])
    except Exception as e:
        print(f"Weather API error: {e}")
        return {
            **FALLBACK_PEST_ALERT,
            "region": region_name,
            "mode": "fallback",
            "error_detail": "Weather API unavailable",
        }

    # ── Calculate risks ────────────────────────────────────────────────
    risks = calculate_pest_risks(weather)
    overall = get_overall_risk(risks)

    # ── Build human-readable alert message ────────────────────────────
    if overall == "SAFE":
        alert_msg = (
            f"All clear in {region_name} today! "
            f"Weather conditions (Humidity: {weather['humidity']}%, Temp: {weather['temperature']}°C) "
            f"are not favourable for cashew pests. Keep monitoring."
        )
    elif overall == "LOW":
        top_pest = risks[0]["pest"] if risks else "minor issues"
        alert_msg = (
            f"Low risk in {region_name}. Watch out for {top_pest}. "
            f"Continue regular monitoring but no immediate action needed."
        )
    elif overall == "MEDIUM":
        top_pests = ", ".join(r["pest"] for r in risks[:2])
        alert_msg = (
            f"MEDIUM RISK in {region_name} — {top_pests} conditions detected. "
            f"Humidity {weather['humidity']}%, Temp {weather['temperature']}°C. "
            f"Inspect your plantation and consider preventive spray."
        )
    else:  # HIGH
        top_pests = ", ".join(r["pest"] for r in risks if r["risk_level"] == "HIGH")
        alert_msg = (
            f"⚠️ HIGH RISK: {top_pests} outbreak likely in {region_name} this week. "
            f"Humidity {weather['humidity']}%, Temp {weather['temperature']}°C. "
            f"Take action today — {risks[0]['recommended_action']}"
        )

    # ── Estimate affected microzones (simplified heuristic) ────────────
    risk_score = {"SAFE": 0, "LOW": 3, "MEDIUM": 8, "HIGH": 14}
    affected_zones = risk_score.get(overall, 0)

    return {
    "region": region_name,
    "coordinates": {
        "lat": coords[0],
        "lon": coords[1]
    },
    "overall_risk": overall,
    "weather": weather,
    "active_risks": risks,
    "alert_message": alert_msg,
    "data_refreshes_hours": 6,
    "affected_microzones": affected_zones,
    "all_talukas": list(GOA_TALUKAS.keys()),
    "mode": "live",
    "powered_by": "Open-Meteo Weather API + Vertex AI Rules Engine",
}
