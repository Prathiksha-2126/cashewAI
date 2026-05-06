"""
Best-Price Sell Window Model — Market timing optimization
"""
from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field


class MarketPrice(BaseModel):
    """Market price data for a taluka"""
    taluka: str
    date: datetime
    price_per_kg: float  # In INR
    market_name: str
    trend: str = Field("stable", example="up|down|stable")


class YieldMaturityEstimate(BaseModel):
    """Estimated yield harvest window"""
    farm_id: str
    estimated_harvest_date: datetime
    maturity_percentage: float = Field(0.0, ge=0, le=100)
    estimated_yield_kg: float
    based_on: str  # "AI prediction"|"historical data"|"user input"


class PricePattern(BaseModel):
    """Historical price pattern analysis"""
    taluka: str
    day_of_season: int  # 1-365
    average_price: float
    price_range: tuple  # (min, max)
    confidence: float


class SellWindowRecommendation(BaseModel):
    """AI recommendation for best sell timing"""
    farm_id: str
    harvest_estimate_date: datetime
    current_date: datetime
    
    # Recommended window
    optimal_start_date: datetime
    optimal_end_date: datetime
    recommended_taluka_market: str
    
    # Price info
    current_price: float
    expected_peak_price: float
    potential_gain: float  # In INR
    potential_gain_percentage: float
    
    # Confidence
    confidence_level: float
    days_to_wait: int
    
    # Message
    recommendation_text: str
    recommendation_konkani: Optional[str] = None
    
    # Alerts
    price_alert_enabled: bool = True
    alert_threshold_price: float


class MarketPriceTrend(BaseModel):
    """Price trend visualization data"""
    taluka: str
    last_30_days_prices: List[tuple]  # (date, price)
    average_price_30d: float
    trend_direction: str = Field(..., example="up|down|stable")
    
    # Comparison
    comparison_previous_year: Optional[float] = None
    year_on_year_change: Optional[float] = None
