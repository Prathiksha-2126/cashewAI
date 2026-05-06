"""
Pre-computed fallback responses.
Used when GEMINI_API_KEY is missing or USE_FALLBACK=true in .env
These look realistic and cover the main demo scenarios.
"""

FALLBACK_DIAGNOSE = {
    "healthy": False,
    "disease_name": "Leaf Miner Infestation",
    "severity": "MEDIUM",
    "confidence": 88.4,
    "symptoms_observed": "Serpentine white mines visible on leaf surface indicating Acrocercops syngramma larval activity.",
    "treatment_steps": [
        "Remove and safely burn all heavily infested leaves.",
        "Spray neem oil solution (5ml per litre of water) on affected areas.",
        "Apply fertiliser around tree roots to strengthen the plant's natural resistance.",
    ],
    "treatment_konkani": [
        "Rogoll panan kaadoni suraksitponnan jaloni takoni.",
        "Neem tel (5ml pratit litre udkant) favarani.",
        "Jhaadasya mulank khata ghaaloni jhaadashi shokti vadovchi.",
    ],
    "prevention_tip": "Monitor new leaf flushes closely during January–March. Apply preventive neem spray at flush emergence.",
    "urgency_days": 3,
    "powered_by": "Gemini Vision AI (fallback mode)",
}

FALLBACK_PEST_ALERT = {
    "region": "Ponda",
    "overall_risk": "HIGH",
    "weather": {
        "temperature": 31.5,
        "humidity": 84,
        "rainfall": 0.0,
        "wind_speed": 12,
    },
    "active_risks": [
        {
            "pest": "Powdery Mildew",
            "risk_level": "HIGH",
            "recommended_action": "Apply wettable sulphur (0.2%) spray immediately. Repeat after 10 days.",
            "recommended_action_konkani": "Wettable sulphur (0.2%) favarani. 10 disancher punha favarani.",
        },
        {
            "pest": "Tea Mosquito Bug",
            "risk_level": "HIGH",
            "recommended_action": "Spray imidacloprid 0.5ml/L or neem oil 5ml/L on tender shoots.",
            "recommended_action_konkani": "Imidacloprid 0.5ml/L spray marani.",
        },
    ],
    "alert_message": "HIGH RISK in Ponda this week. Humidity at 84% and temperature 31°C are ideal conditions for Powdery Mildew and Tea Mosquito Bug. Apply sulphur spray and check tender shoots today.",
    "data_refreshes_hours": 6,
    "affected_microzones": 14,
    "powered_by": "Vertex AI Pest Prediction (fallback mode)",
}

# Language-specific fallback responses for when Gemini quota is exceeded
FALLBACK_CHAT_KONKANI = {
    "response": "Tumchya cashew plantacho problem samjlo. He Tea Mosquito Bug asonk shakta. Ek photo dhada, hanv tuka sarki mahiti ditolo. Tuvem neem oil spray kelam?",
    "language_detected": "konkani",
    "follow_up_suggestions": [
        "Khata kitem ghalchem?",
        "Harvest kennacha?",
        "Keedo upadtana kitem?",
    ],
    "powered_by": "Gemini 1.5 Pro (fallback mode)",
}

FALLBACK_CHAT_HINDI = {
    "response": "आपके काजू पौधे की समस्या समझ आई। यह Tea Mosquito Bug हो सकता है। एक फोटो भेजें, मैं आपको सही जानकारी दूंगा। क्या आपने नीम ऑयल स्प्रे किया है?",
    "language_detected": "hindi",
    "follow_up_suggestions": [
        "खाद कब डालें?",
        "कटाई का सही समय?",
        "कीट से बचाव?",
    ],
    "powered_by": "Gemini 1.5 Pro (fallback mode)",
}

FALLBACK_CHAT_ENGLISH = {
    "response": "I understand your cashew plant problem. It could be Tea Mosquito Bug. Send me a photo and I can give you accurate information. Have you tried neem oil spray?",
    "language_detected": "english",
    "follow_up_suggestions": [
        "How to use fertiliser?",
        "Harvest time?",
        "Prevent pests?",
    ],
    "powered_by": "Gemini 1.5 Pro (fallback mode)",
}

# Default fallback for backward compatibility
FALLBACK_CHAT = FALLBACK_CHAT_KONKANI
