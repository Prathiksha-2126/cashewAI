"""
Voice Crop Diary Model — Voice-to-text seasonal logging
"""
from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field


class DiaryEntry(BaseModel):
    """Single voice or text diary entry"""
    entry_id: str
    timestamp: datetime
    voice_file_url: Optional[str] = None
    transcript: str
    transcript_konkani: Optional[str] = None
    language: str = "konkani"
    
    # Auto-tagging
    tags: List[str] = []  # e.g., ["observation", "spray", "weather", "fertilizer"]
    
    # Extracted data
    trees_affected: Optional[int] = None
    action_type: Optional[str] = None  # spray|fertilizer|observation|other
    location_section: Optional[str] = None
    
    # AI enrichment
    ai_insight: Optional[str] = None
    ai_insight_konkani: Optional[str] = None
    recommended_action: Optional[str] = None


class WeeklyDiarySummary(BaseModel):
    """Auto-generated weekly summary from diary entries"""
    week_start: datetime
    week_end: datetime
    total_entries: int
    
    sprayings_logged: int
    fertilizers_applied: List[str]
    observations: List[str]
    
    # AI summary
    summary_text: str
    summary_konkani: str
    
    health_alerts: List[str]
    recommended_actions: List[str]
    
    soil_moisture_trend: Optional[str] = None


class DiaryInsight(BaseModel):
    """Extracted data point from diary"""
    date: datetime
    insight_type: str  # "disease", "pest", "treatment", "observation"
    text: str
    severity: Optional[str] = None
    next_action: Optional[str] = None


class SeasonalDiaryReport(BaseModel):
    """Full season summary"""
    season_year: int
    season_name: str = "Kharif"  # or "Rabi"
    total_entries: int
    entries_by_week: int
    
    diseases_noted: List[str]
    treatments_applied: List[str]
    yields_noted: Optional[str] = None
    
    # Timeline visualization data
    timeline: List[DiaryInsight]
    
    # Shareable report
    report_text: str
    report_konkani: str
