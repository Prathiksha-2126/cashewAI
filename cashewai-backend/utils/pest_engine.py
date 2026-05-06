"""
Pest outbreak prediction engine.

Uses Open-Meteo (free, no API key) to get real-time weather for any
lat/lon, then applies rule-based agronomic logic to calculate pest
risk levels specific to Goa's cashew growing conditions.

Rules are based on ICAR-Cashew Research Station published thresholds.
"""

import httpx
from typing import Optional

WEATHER_API = "https://api.open-meteo.com/v1/forecast"

# ── Pest risk rules (from ICAR cashew agronomy guidelines) ────────────
# Each rule uses current conditions:
#   h = relative humidity (%)
#   t = temperature (°C)
#   r = precipitation (mm)
#   w = wind speed (km/h)
PEST_RULES = [
    {
        "pest": "Powdery Mildew",
        "check": lambda h, t, r, w: h >= 85 and 25 <= t <= 35 and r <= 2,
        "risk": "HIGH",
        "action": "Apply wettable sulphur (0.2%) spray immediately. Repeat after 10 days.",
        "action_konkani": "Wettable sulphur (0.2%) favarani. 10 disancher punha favarani.",
    },
    {
        "pest": "Tea Mosquito Bug",
        # Tightened + includes wind/rain to avoid always-on triggering across all talukas.
        # Tea mosquito bug pressure typically increases in warm + humid + calmer conditions.
        "check": lambda h, t, r, w: h >= 78 and t >= 29 and r <= 1.5 and w <= 14,
        "risk": "HIGH",
        "action": "Spray imidacloprid 0.5ml/L or neem oil 5ml/L on tender shoots.",
        "action_konkani": "Imidacloprid 0.5ml/L spray marani. Neem tel 5ml/L vadaparani.",
    },
    {
        "pest": "Cashew Stem & Root Borer",
        "check": lambda h, t, r, w: t >= 32 and h < 60 and r <= 1,
        "risk": "MEDIUM",
        "action": "Apply chlorpyrifos paste on trunk. Remove dead wood.",
        "action_konkani": "Chlorpyrifos khodo laoni. Marteli fandiya kadhoni.",
    },
    {
        "pest": "Leaf Miner",
        "check": lambda h, t, r, w: 60 <= h <= 80 and t >= 28 and r <= 2.5,
        "risk": "MEDIUM",
        "action": "Spray monocrotophos 1.5ml/L. Remove and burn affected leaves.",
        "action_konkani": "Monocrotophos 1.5ml/L favarani. Rogoll panan kadoni jaloni takoni.",
    },
    {
        "pest": "Anthracnose",
        "check": lambda h, t, r, w: h >= 80 and r > 5,
        "risk": "MEDIUM",
        "action": "Apply copper oxychloride 3g/L spray. Improve canopy ventilation.",
        "action_konkani": "Copper oxychloride 3g/L favarani. Jhad vadapani.",
    },
]

# ── Goa taluka GPS coordinates ─────────────────────────────────────────
GOA_TALUKAS = {
    "Ponda": (15.4037, 74.0147),
    "Panaji": (15.4989, 73.8278),
    "Mapusa": (15.5937, 73.8093),
    "Margao": (15.2832, 73.9862),
    "Vasco": (15.3958, 73.8159),
    "Bicholim": (15.5967, 73.9536),
    "Quepem": (15.2127, 74.0769),
    "Canacona": (15.0131, 74.0668),
    "Pernem": (15.7241, 73.7958),
    "Sanguem": (15.2280, 74.1493),
    "Verna": (15.3787, 73.9539),
}


async def get_weather(lat: float, lon: float) -> dict:
    """Fetch current weather from Open-Meteo (free, no API key needed)."""
    params = {
        "latitude": lat,
        "longitude": lon,
        "current": "temperature_2m,relative_humidity_2m,precipitation,wind_speed_10m",
        "timezone": "Asia/Kolkata",
    }
    async with httpx.AsyncClient(timeout=10.0) as client:
        resp = await client.get(WEATHER_API, params=params)
        resp.raise_for_status()
        data = resp.json()
        current = data["current"]
        return {
            "temperature": current["temperature_2m"],
            "humidity": current["relative_humidity_2m"],
            "rainfall": current["precipitation"],
            "wind_speed": current["wind_speed_10m"],
        }


def calculate_pest_risks(weather: dict) -> list:
    """Apply agronomic rules to weather data and return active pest risks."""
    h = weather["humidity"]
    t = weather["temperature"]
    r = weather["rainfall"]
    w = weather.get("wind_speed", 0)

    active_risks = []
    for rule in PEST_RULES:
        try:
            if rule["check"](h, t, r, w):
                active_risks.append({
                    "pest": rule["pest"],
                    "risk_level": rule["risk"],
                    "recommended_action": rule["action"],
                    "recommended_action_konkani": rule["action_konkani"],
                })
        except Exception:
            pass

    # Sort HIGH risk first
    active_risks.sort(key=lambda x: 0 if x["risk_level"] == "HIGH" else 1)
    return active_risks


def get_overall_risk(risks: list) -> str:
    if any(r["risk_level"] == "HIGH" for r in risks):
        return "HIGH"
    if any(r["risk_level"] == "MEDIUM" for r in risks):
        return "MEDIUM"
    if risks:
        return "LOW"
    return "SAFE"


def get_region_coords(region: Optional[str]) -> tuple:
    """Return lat/lon for a Goa taluka name, defaulting to Ponda."""
    if region and region in GOA_TALUKAS:
        return GOA_TALUKAS[region]
    return GOA_TALUKAS["Ponda"]
