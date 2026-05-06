"""
Spray Reminder & Verification Loop Model — Treatment effectiveness tracking
"""
from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field


class SprayReminder(BaseModel):
    """After-diagnosis spray reminder"""
    reminder_id: str
    diagnosis_id: str
    disease_name: str
    recommended_pesticide: str
    recommended_pesticide_konkani: Optional[str] = None
    spray_window_days: int
    
    # Reminder schedule
    created_date: datetime
    first_reminder_date: datetime
    verification_date: datetime  # When to check if spray helped
    
    # Status
    sprayed: bool = False
    spray_date: Optional[datetime] = None
    verified: bool = False
    effectiveness: Optional[str] = None  # "improving"|"no_change"|"worse"


class VerificationResult(BaseModel):
    """Photo verification of treatment effectiveness"""
    verification_id: str
    reminder_id: str
    
    # Original photo
    original_photo_url: str
    original_photo_date: datetime
    
    # Verification photo (5 days later)
    verification_photo_url: str
    verification_photo_date: datetime
    
    # AI comparison
    disease_progress: str = Field(..., example="improving|stable|worsening")
    confidence_level: float = Field(0.0, ge=0, le=1)
    
    # Recommendation
    recommendation: str
    recommendation_konkani: Optional[str] = None
    
    # Success flag
    treatment_successful: bool


class TreatmentFeedback(BaseModel):
    """Farmer feedback on treatment"""
    farmer_input: str
    spray_actually_done: bool
    additional_notes: Optional[str] = None
    next_action: Optional[str] = None


class SprayLogEntry(BaseModel):
    """Log entry for each spray"""
    entry_id: str
    tree_id: str
    date: datetime
    pesticide_name: str
    quantity_ml: Optional[float] = None
    reason: str  # disease_name or prevention
    cost_rupees: Optional[float] = None
    effectiveness_rating: Optional[int] = None  # 1-5 scale
    notes: Optional[str] = None


class EffectivenessAnalytics(BaseModel):
    """Analytics on treatment effectiveness across all users"""
    pesticide_name: str
    disease_name: str
    
    total_treatments: int
    successful_treatments: int
    success_rate: float = Field(0.0, ge=0, le=1)
    
    average_improvement_days: int
    confidence_level: float
    
    # Recommendations
    recommended: bool
    recommendation_text: str
