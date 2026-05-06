import os
from datetime import datetime, timezone

from fastapi import APIRouter, Query
from typing import Optional

from utils.pest_engine import get_weather, get_region_coords

router = APIRouter()


def use_fallback() -> bool:
    return os.getenv("USE_FALLBACK", "false").lower() == "true"


@router.get("")
async def get_live_weather(
    region: Optional[str] = Query(
        default=None,
        description="Goa taluka name e.g. Ponda, Mapusa, Margao",
    ),
    lat: Optional[float] = Query(default=None, description="Latitude"),
    lon: Optional[float] = Query(default=None, description="Longitude"),
):
    if lat is not None and lon is not None:
        coords = (lat, lon)
        region_name = region or f"{lat:.2f}, {lon:.2f}"
    elif region:
        coords = get_region_coords(region)
        region_name = region
    else:
        coords = get_region_coords("Ponda")
        region_name = "Ponda"

    if use_fallback():
        return {
            "location": region_name,
            "temperature": 31.0,
            "humidity": 84.0,
            "rainfall": 0.0,
            "wind_speed": 12.0,
            "condition": "Unknown",
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "mode": "fallback",
        }

    weather = await get_weather(coords[0], coords[1])
    condition = "Rain" if weather.get("rainfall", 0) and weather["rainfall"] > 0 else "Clear"

    return {
        "location": region_name,
        "temperature": weather["temperature"],
        "humidity": weather["humidity"],
        "rainfall": weather["rainfall"],
        "wind_speed": weather["wind_speed"],
        "condition": condition,
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "coordinates": {"lat": coords[0], "lon": coords[1]},
        "mode": "live",
        "powered_by": "Open-Meteo Weather API",
    }
