"""
Seasonal Action Countdown Model — Critical date reminders
"""
from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field


class SeasonalRiskWindow(BaseModel):
    """Risk window for a specific disease/pest in a season"""
    disease_name: str
    risk_start_month: int  # 1-12
    risk_end_month: int    # 1-12
    
    peak_month: int
    severity_at_peak: str = Field("high", example="low|medium|high|critical")
    
    recommended_spray_days_before: int  # How many days before peak
    sprays_needed: int
    
    spray_types: List[str]  # e.g., ["Copper Oxychloride", "Neem Oil"]
    mortality_risk: str  # "low"|"medium"|"high"


class SeasonalCalendar(BaseModel):
    """Cashew farming calendar for a taluka/region"""
    taluka: str
    year: int
    
    critical_windows: List[SeasonalRiskWindow]
    
    # Key dates
    pre_flowering_spray_date: datetime
    flowering_date: datetime
    nut_setting_date: datetime
    maturation_period: tuple  # (start_date, end_date)
    harvest_window: tuple
    
    irrigation_schedule: List[dict]  # Date and details
    fertilizer_schedule: List[dict]


class CountdownAlert(BaseModel):
    """Countdown notification for farmer"""
    alert_id: str
    disease_name: str
    days_remaining: int
    
    # Color coding
    urgency: str = Field(..., example="green|amber|red")  # Based on days remaining
    
    # Message
    title: str
    message: str
    message_konkani: Optional[str] = None
    
    # Action
    action_type: str  # "spray"|"inspect"|"prepare"
    recommended_pesticides: List[str]
    
    # Reminder
    first_notification_date: datetime
    reminder_frequency: str = "daily"  # daily|every_3_days|weekly


class SeasonalActionPlan(BaseModel):
    """Complete action plan for the season"""
    farmer_location: str  # taluka
    season_year: int
    total_actions: int
    
    # Grouped actions
    immediate_actions: List[dict]  # Next 7 days
    upcoming_actions: List[dict]   # Next 14-30 days
    future_actions: List[dict]     # Next 30+ days
    
    # Timeline summary
    action_timeline: List[tuple]  # (date, action_description)
    
    # Widget data
    next_critical_action: str
    days_until_next_action: int
    action_countdown_color: str  # "green"|"amber"|"red"


class HomeScreenWidget(BaseModel):
    """Data for home screen countdown widget"""
    title: str = "Next Critical Action"
    action_name: str
    days_remaining: int
    urgency_color: str
    icon: str
    reminder_enabled: bool
    days_until_color_changes: dict  # {days: color}
