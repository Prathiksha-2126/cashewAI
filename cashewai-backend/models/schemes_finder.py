"""
Government Scheme Finder Model — Subsidy discovery and matching
"""
from typing import List, Optional
from pydantic import BaseModel, Field


class GovernmentScheme(BaseModel):
    """Government subsidy/scheme details"""
    scheme_id: str
    scheme_name: str = Field(..., example="NHM Cashew Subsidy")
    ministry: str = Field(..., example="National Horticulture Mission")
    subsidy_type: str = Field(..., example="cashew|irrigation|soil|organic")
    amount_range: dict = Field(..., example={"min": 5000, "max": 8500})  # in INR
    
    # Eligibility criteria
    min_farm_size_ha: float = 0.0
    max_farm_size_ha: Optional[float] = None
    requires_organic_cert: bool = False
    age_min: int = 0
    income_limit: Optional[int] = None
    
    description: str
    description_konkani: Optional[str] = None
    
    # Application details
    documents_required: List[str]
    application_url: Optional[str] = None
    contact_phone: Optional[str] = None
    
    # Timeline
    application_deadline: Optional[str] = None
    processing_days: int = Field(30)
    
    # Relevance
    priority: str = Field("medium", example="low|medium|high")


class FarmerProfile(BaseModel):
    """Farmer details for scheme matching"""
    farm_size_hectares: float
    taluka: str
    is_organic: bool = False
    annual_income: Optional[int] = None
    age: int
    primary_focus: str = Field(..., example="irrigation|yield|pest|disease|soil")
    has_certification: bool = False
    is_cooperative_member: bool = False
    owns_other_crops: bool = False


class SchemeMatchResult(BaseModel):
    """Result of scheme eligibility matching"""
    scheme: GovernmentScheme
    is_eligible: bool
    match_percentage: float = Field(0.0, ge=0, le=100)
    reasons: List[str]
    estimated_amount: float  # Expected subsidy in INR


class SchemesFinderResponse(BaseModel):
    """Results from scheme finder"""
    farmer_profile: FarmerProfile
    total_eligible: int
    total_potential_amount: float  # In INR
    eligible_schemes: List[SchemeMatchResult]
    
    # Grouped by priority
    priority_schemes: List[SchemeMatchResult]
    secondary_schemes: List[SchemeMatchResult]
    
    # Helper
    next_deadline: Optional[str] = None
    recommendation: str  # Natural language recommendation


class ApplicationHelper(BaseModel):
    """Helper for scheme application"""
    scheme_id: str
    draft_letter: str  # Auto-generated application letter
    draft_letter_konkani: Optional[str] = None
    documents_checklist: List[dict]
    estimated_processing_days: int
    advisor_contact: Optional[str] = None
