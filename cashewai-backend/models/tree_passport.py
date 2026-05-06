"""
Tree Health Passport Model — Per-tree tracking and history
"""
from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field


class TreeIdentity(BaseModel):
    """Individual tree metadata"""
    tree_id: str = Field(..., example="TREE_12")
    tree_name: str = Field(..., example="Kaju Zad #12")
    orchard_name: str = Field(..., example="Bimbli Orchard")
    section: str = Field(..., example="B")
    taluka: str = Field(..., example="North Goa")
    coordinates: Optional[dict] = Field(None, example={"lat": 15.3, "lon": 73.8})
    planted_year: int = Field(..., example=2015)
    variety: str = Field("Cashew", example="Cashew")


class HistoryEntry(BaseModel):
    """Timeline entry for tree events"""
    date: datetime
    event_type: str = Field(..., example="disease|spray|treatment|observation")
    title: str = Field(..., example="Anthracnose 2023")
    description: str
    severity: Optional[str] = Field(None, example="critical")
    action_taken: Optional[str] = None
    ai_insight: Optional[str] = None
    photo_url: Optional[str] = None


class AIChodd(BaseModel):
    """AI Insight/Chodd for recurring issues"""
    insight_text: str
    insight_konkani: Optional[str] = None
    confidence_level: float = Field(0.0, ge=0, le=1)
    action_required: bool
    action_description: Optional[str] = None


class TreeHealthPassport(BaseModel):
    """Complete tree health record"""
    identity: TreeIdentity
    history: List[HistoryEntry] = []
    ai_chodd: Optional[AIChodd] = None
    last_diagnosis: Optional[datetime] = None
    last_spray: Optional[datetime] = None
    health_status: str = Field("healthy", example="healthy|warning|critical")
    
    # Annual health report
    diseases_this_year: int = 0
    treatments_this_year: int = 0
    sprays_this_year: int = 0
    
    # Summary for UI
    next_action: Optional[str] = None
    confidence_score: float = Field(0.8, ge=0, le=1)


class FarmHealthReport(BaseModel):
    """Annual farm health PDF report"""
    farm_name: str
    taluka: str
    total_trees: int
    trees_healthy: int
    trees_warning: int
    trees_critical: int
    diseases_detected: List[str]
    recommendations: List[str]
    generated_date: datetime
    summary_konkani: Optional[str] = None
