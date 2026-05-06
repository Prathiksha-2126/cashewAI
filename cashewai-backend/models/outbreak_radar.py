"""
Neighbour Outbreak Radar Model — Community pest alerts
"""
from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field


class OutbreakReport(BaseModel):
    """Anonymous disease report from a farmer"""
    report_id: str
    disease_name: str = Field(..., example="Tea Mosquito Bug")
    taluka: str = Field(..., example="Ponda")
    latitude: float
    longitude: float
    radius_km: float = Field(2.0, ge=0.1, le=10)
    severity: str = Field("high", example="low|medium|high|critical")
    reported_date: datetime
    spray_window_days: int = Field(7, ge=1, le=14)
    treatment_recommendation: str
    confidence_level: float = Field(0.8, ge=0, le=1)
    active: bool = True
    farmer_count: int = 1  # Anonymous, just count


class OutbreakRadarResponse(BaseModel):
    """Active outbreak radar for a farmer"""
    farmer_location: tuple = Field(..., example=(15.3, 73.8))  # lat, lon
    nearby_outbreaks: List[OutbreakReport]
    urgent_count: int
    high_risk_count: int
    safe_zones: List[dict]  # Safe regions in taluka
    
    # Community info
    neighbors_spraying: int = 0
    reports_last_24h: int = 0
    taluka_status: str = Field("safe", example="safe|alert|critical")
    
    # Recommendations
    recommended_spray_window: str
    recommended_pesticides: List[str]


class CommunityAlert(BaseModel):
    """Notification sent to farmers in outbreak zone"""
    alert_id: str
    disease: str
    distance_km: float
    urgency: str
    message: str
    action_button_text: str = "View Spray Guide"
    days_to_spray: int
