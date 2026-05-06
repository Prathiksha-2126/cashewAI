# CashewAI — Data & Research Package
# For: Neha Jamakala (Data & Research)
# ================================================================
# Your job is to make the AI give accurate, useful answers.
# This file has everything you need:
#   1. Cashew disease reference database
#   2. Konkani farming glossary
#   3. Improved Gemini prompts to test
#   4. 10 test scenarios for the demo
#   5. Goa-specific farming calendar
# ================================================================


# ════════════════════════════════════════════════════════════════
# SECTION 1 — CASHEW DISEASE DATABASE
# Source: ICAR-Directorate of Cashew Research, Puttur
# ════════════════════════════════════════════════════════════════

CASHEW_DISEASES = {

    "cashew_trunk_borer": {
        "scientific_name": "Plocaederus ferrugineus",
        "common_names": {
            "english": "Cashew Trunk and Branch Borer",
            "konkani": "Kaaju jhaadasya butaacho keeda",
            "hindi": "काजू तना बोरर",
            "marathi": "काजू खोड कीड"
        },
        "severity": "HIGH",
        "season": "Year-round, peak March–June",
        "symptoms": [
            "Circular bore holes (5-10mm diameter) on trunk and branches",
            "Sawdust-like frass at base of bore holes",
            "Gummy exudate oozing from bark",
            "Wilting and dieback of branches above infestation",
            "Yellowing of leaves on affected branches"
        ],
        "causes": "Adult beetles lay eggs in bark crevices. Larvae bore into wood and feed on sapwood.",
        "weather_trigger": "Hot dry weather (temp > 32°C) weakens trees and increases susceptibility",
        "treatment": {
            "immediate": [
                "Probe bore holes with a wire to kill larvae",
                "Inject kerosene or petrol into holes using a syringe, then seal with clay",
                "Apply chlorpyrifos paste (2ml/L water) on trunk"
            ],
            "follow_up": [
                "Paint trunk with Bordeaux mixture (copper sulphate + lime) up to 1m height",
                "Remove and burn severely affected branches",
                "Apply carbaryl 0.1% spray on trunk monthly"
            ],
            "organic": [
                "Apply neem cake around root zone",
                "Spray neem oil emulsion (3%) on trunk"
            ]
        },
        "treatment_konkani": [
            "Butil paytachi tar lodaa ghaaloni aatlo keeda maar",
            "Kerosene syringe vapar bhangraant ghaloni maati laav",
            "Chlorpyrifos (2ml/L) jhaadasya butak faav"
        ],
        "prevention": "Avoid wounding bark during pruning. Keep plantation clean. Apply tar on pruning cuts.",
        "economic_impact": "Can kill entire trees if untreated. Up to 100% loss on affected trees."
    },

    "tea_mosquito_bug": {
        "scientific_name": "Helopeltis antonii",
        "common_names": {
            "english": "Tea Mosquito Bug / Cashew Mosquito Bug",
            "konkani": "Kaaju dankemaar / Maachharda keeda",
            "hindi": "चाय मच्छर बग",
            "marathi": "चहा डास किडा"
        },
        "severity": "HIGH",
        "season": "January–April (peak during new flush and flowering)",
        "symptoms": [
            "Dark brown/black necrotic lesions on tender shoots",
            "Lesions surrounded by yellow halo",
            "Wilting and drooping of shoot tips ('shepherd's crook')",
            "Shrivelling of young cashew apples and nuts",
            "Gummy secretion at feeding spots"
        ],
        "causes": "Adults and nymphs puncture tender plant tissue and suck sap. Inject toxic saliva causing necrosis.",
        "weather_trigger": "Humidity > 75%, cloudy weather. Population explodes during new leaf flushes.",
        "treatment": {
            "immediate": [
                "Spray carbaryl 0.1% or endosulfan 0.07% on tender shoots",
                "Spray imidacloprid 0.5ml per litre in evening hours",
                "Remove and destroy heavily infested shoots"
            ],
            "follow_up": [
                "Repeat spray every 10-12 days during flush period",
                "Spray monocrotophos 0.05% before flowering"
            ],
            "organic": [
                "Spray neem oil 5ml per litre with mild soap as emulsifier",
                "Install yellow sticky traps to monitor population"
            ]
        },
        "treatment_konkani": [
            "Navam pallav yet tasach imidacloprid (0.5ml/L) saanjech maaru",
            "10-12 disaani punha favarani",
            "Neem tel (5ml/L) + saaboon ghaloni favarani chalat"
        ],
        "prevention": "Monitor new flushes closely. Spray preventively at flush emergence. Maintain diversity with shade trees.",
        "economic_impact": "30-80% yield loss during heavy infestation. Major threat during flowering."
    },

    "powdery_mildew": {
        "scientific_name": "Oidium anacardii",
        "common_names": {
            "english": "Powdery Mildew of Cashew",
            "konkani": "Peet buri / Chuna dulo",
            "hindi": "पाउडरी फफूंदी",
            "marathi": "भुरी रोग"
        },
        "severity": "MEDIUM-HIGH",
        "season": "January–March (peak during inflorescence emergence)",
        "symptoms": [
            "White powdery coating on leaves, inflorescence, and young nuts",
            "Yellowing and curling of affected leaves",
            "Shedding of flowers and young fruits",
            "Stunted shoot growth",
            "In severe cases: complete inflorescence death"
        ],
        "causes": "Fungal infection. Spreads via airborne spores. Favoured by high humidity + moderate temperature.",
        "weather_trigger": "Relative humidity 85-95%, temperature 25-30°C. Common after morning mist in Goa.",
        "treatment": {
            "immediate": [
                "Spray wettable sulphur (0.2%) immediately on seeing symptoms",
                "Apply dinocap 0.1% or triadimefon 0.1%",
                "Spray in early morning or evening — avoid midday"
            ],
            "follow_up": [
                "Repeat sulphur spray every 10 days during susceptible period",
                "Spray carbendazim 0.1% as alternating fungicide"
            ],
            "organic": [
                "Spray potassium bicarbonate solution (5g/L)",
                "Spray diluted milk (1:9 ratio with water) — proven effective"
            ]
        },
        "treatment_konkani": [
            "Wettable sulphur (0.2%) tatkaal favarani",
            "Sakaalichey vel fodnyapurvee spray karum naka — saanjech kara",
            "10 disaani punha favarani flowering sangta"
        ],
        "prevention": "Spray preventively at inflorescence emergence (Feb). Ensure good air circulation by pruning.",
        "economic_impact": "Up to 30% yield reduction in severe years. Main fungal disease in Goa."
    },

    "leaf_miner": {
        "scientific_name": "Acrocercops syngramma",
        "common_names": {
            "english": "Cashew Leaf Miner",
            "konkani": "Paana aatlolo keeda",
            "hindi": "पत्ती खनक",
            "marathi": "पान खाणारा किडा"
        },
        "severity": "MEDIUM",
        "season": "Year-round, peak during new flushes",
        "symptoms": [
            "Irregular silvery/white serpentine mines on leaf surface",
            "Blistering and puckering of leaf tissue",
            "Early leaf drop in severe infestations",
            "Leaves curl and turn brown at mining sites",
            "Tiny larvae visible inside mines when held to light"
        ],
        "causes": "Larvae mine inside leaf tissue and feed on mesophyll cells.",
        "weather_trigger": "Warm humid conditions 60-80% RH. Coincides with new leaf flush periods.",
        "treatment": {
            "immediate": [
                "Remove and burn heavily mined leaves",
                "Spray monocrotophos 1.5ml per litre",
                "Spray profenophos 2ml per litre"
            ],
            "organic": [
                "Spray neem oil 5ml per litre with sticker",
                "Release natural predators — parasitic wasps"
            ]
        },
        "treatment_konkani": [
            "Rogoll panan kaadoni suraksitponnan jaloni takoni",
            "Monocrotophos (1.5ml/L) favarani",
            "Neem tel (5ml/L) soap ghaloni maaru"
        ],
        "prevention": "Apply systemic insecticide at flush emergence. Avoid over-fertilising with nitrogen.",
        "economic_impact": "Reduces photosynthetic area. Weakens trees for other infections. 10-15% indirect yield loss."
    },

    "anthracnose": {
        "scientific_name": "Colletotrichum gloeosporioides",
        "common_names": {
            "english": "Anthracnose / Die-back",
            "konkani": "Kaalu daag / Paan korapat",
            "hindi": "एन्थ्रेकनोज",
            "marathi": "अँथ्रॅकनोज"
        },
        "severity": "MEDIUM",
        "season": "June–September (monsoon), also December–January",
        "symptoms": [
            "Dark brown to black irregular spots on leaves",
            "Spots with yellow halo, eventually coalescing",
            "Tip and margin blight ('die-back') of young shoots",
            "Dark sunken lesions on cashew fruits and nuts",
            "Premature fruit drop"
        ],
        "causes": "Fungal pathogen. Spread by rain splash and wind. Infects through wounds and natural openings.",
        "weather_trigger": "Heavy rainfall, humidity > 80%, temperature 25-30°C. Peak during monsoon.",
        "treatment": {
            "immediate": [
                "Prune and burn infected shoots and branches",
                "Spray copper oxychloride 3g per litre",
                "Apply mancozeb 2.5g per litre"
            ],
            "follow_up": [
                "Spray at fortnightly intervals during monsoon",
                "Apply carbendazim 0.1% after monsoon"
            ]
        },
        "treatment_konkani": [
            "Rogoll fandiya kaadoni jaloni taakoni",
            "Copper oxychloride (3g/L) favarani",
            "Paaus kaalaant 15 disaani punha spray kara"
        ],
        "prevention": "Maintain canopy ventilation. Avoid waterlogging. Apply Bordeaux mixture before monsoon.",
        "economic_impact": "Significant fruit loss during monsoon. Major post-harvest quality issue."
    },

    "nutrient_deficiency": {
        "scientific_name": "N/A — Physiological disorder",
        "common_names": {
            "english": "Nutrient Deficiency",
            "konkani": "Khatyaachi garaz / Jeevantatvaanche kami",
            "hindi": "पोषक तत्वों की कमी",
            "marathi": "पोषणद्रव्यांची कमतरता"
        },
        "severity": "LOW-MEDIUM",
        "season": "Year-round, worsens during dry season",
        "types": {
            "nitrogen_deficiency": {
                "symptoms": "General yellowing (chlorosis) starting from older leaves. Stunted growth.",
                "treatment": "Apply urea 10g per litre as foliar spray. Add farm yard manure.",
                "treatment_konkani": "Urea (10g/L) panaavari faav. Shendaat khat ghal."
            },
            "zinc_deficiency": {
                "symptoms": "Small leaves, interveinal chlorosis, 'little leaf' symptom, distorted growth.",
                "treatment": "Spray zinc sulphate 0.5% twice at 15-day intervals.",
                "treatment_konkani": "Zinc sulphate (0.5%) donda spray kara 15 disaant."
            },
            "iron_deficiency": {
                "symptoms": "Young leaves turn pale yellow/white while veins remain green (interveinal chlorosis).",
                "treatment": "Apply ferrous sulphate 0.5% as foliar spray in the evening.",
                "treatment_konkani": "Ferrous sulphate (0.5%) saanjech favarani."
            },
            "boron_deficiency": {
                "symptoms": "Death of growing tips, hollow nuts, poor fruit set.",
                "treatment": "Spray borax 0.1% during flowering.",
                "treatment_konkani": "Phulpana vel borax (0.1%) favarani."
            }
        }
    }
}


# ════════════════════════════════════════════════════════════════
# SECTION 2 — KONKANI FARMING GLOSSARY
# For Gemini prompts — ensures correct local terminology
# ════════════════════════════════════════════════════════════════

KONKANI_GLOSSARY = {
    # Plant parts
    "leaf": "paan / pallo",
    "trunk": "buta / khodo",
    "branch": "fandio",
    "root": "mul",
    "flower": "phul",
    "fruit/cashew apple": "kaaju bicho / foll",
    "nut/kernel": "bij / beej",
    "shoot": "navam pallav",
    "bark": "sal",

    # Diseases & pests
    "disease": "rog",
    "pest": "keeda",
    "fungus": "bukki / buri",
    "insect": "keeda / jodon",
    "infection": "rog lagla",
    "infestation": "keedyaancha tras",

    # Farming actions
    "spray": "faavarani / spray kaarum",
    "prune": "kaapani / chhantani",
    "fertilise": "khata ghalani",
    "harvest": "kaadhani / kandani",
    "water/irrigate": "udak ghalani",
    "plant": "laavani",
    "burn (infected material)": "jaloni taakani",
    "remove": "kaadoni taakani",

    # Treatments
    "neem oil": "neem tel",
    "sulphur spray": "gandhak faav",
    "fertiliser": "khata",
    "fungicide": "bukki naashot / fungicide",
    "insecticide": "keeda naashat",
    "organic spray": "naisargik faav",
    "urea": "urea",

    # Severity levels
    "high risk": "mhott dhaako",
    "medium risk": "madhyam dhaako",
    "low risk": "thodlo dhaako",
    "urgent": "ghadibadi / tatkaal",
    "healthy": "thanderpannan / bare",

    # Time
    "immediately": "tatkaal / lagech",
    "this week": "ho aathavdo",
    "in 10 days": "dha disaant",
    "before monsoon": "paaus yeniapurvee",
    "during flowering": "phulpana kaalaant",

    # Questions farmers ask
    "What is wrong with my plant?": "Mhajea jhaadasik kitem zaala?",
    "When to harvest?": "Kednaa kaadchem?",
    "How to treat?": "Kitem ilaaz kaarum?",
    "Is it serious?": "Ghodd aasa kitee?",
    "What to spray?": "Kitem faavaraum?",
}


# ════════════════════════════════════════════════════════════════
# SECTION 3 — GOA CASHEW FARMING CALENDAR
# Tell Gemini what season it is so advice is time-appropriate
# ════════════════════════════════════════════════════════════════

GOA_CASHEW_CALENDAR = {
    "January": {
        "stage": "Pre-flowering / Early flowering",
        "key_activities": [
            "Watch for Tea Mosquito Bug on new flushes",
            "Apply preventive Powdery Mildew spray (wettable sulphur)",
            "First fertiliser dose (N:P:K = 30:15:15)"
        ],
        "critical_pest": "Tea Mosquito Bug",
        "weather": "Cool dry, humidity 60-70%"
    },
    "February": {
        "stage": "Peak flowering",
        "key_activities": [
            "Do NOT spray insecticides during peak flowering (kills pollinators)",
            "Monitor Powdery Mildew daily",
            "Apply boron spray for better fruit set"
        ],
        "critical_pest": "Powdery Mildew",
        "weather": "Warm dry, humidity rising 70-80%"
    },
    "March": {
        "stage": "Fruit development / Early harvest",
        "key_activities": [
            "Harvest begins — cashew apple turns yellow/red when ripe",
            "Watch for Trunk Borer in hot dry conditions",
            "Apply second fertiliser dose"
        ],
        "critical_pest": "Cashew Trunk Borer",
        "weather": "Hot dry, temp 32-36°C"
    },
    "April": {
        "stage": "Peak harvest",
        "key_activities": [
            "Harvest daily — fruits fall and ferment quickly",
            "Separate apple from nut immediately",
            "Begin feni juice extraction"
        ],
        "critical_pest": "Post-harvest quality (Anthracnose on nuts)",
        "weather": "Very hot, pre-monsoon humidity rising"
    },
    "May": {
        "stage": "Late harvest / Post-harvest",
        "key_activities": [
            "Complete harvest before monsoon",
            "Apply Bordeaux mixture before monsoon starts",
            "Pruning of dead wood"
        ],
        "critical_pest": "Anthracnose (monsoon preparation)",
        "weather": "Hot humid, approaching monsoon"
    },
    "June": {
        "stage": "Monsoon — vegetative growth",
        "key_activities": [
            "Apply third fertiliser dose after first monsoon rain",
            "Watch for Anthracnose in wet conditions",
            "Soil conservation and drainage management"
        ],
        "critical_pest": "Anthracnose, Root Rot",
        "weather": "Heavy rain, humidity 85-95%"
    },
    "July-September": {
        "stage": "Active monsoon — vegetative growth",
        "key_activities": [
            "Weed management",
            "Apply fungicide for Anthracnose every 15 days",
            "No major pest activity"
        ],
        "critical_pest": "Anthracnose",
        "weather": "Peak monsoon"
    },
    "October-November": {
        "stage": "Post-monsoon / Rest",
        "key_activities": [
            "Apply final fertiliser dose",
            "Major pruning to shape canopy",
            "Soil preparation"
        ],
        "critical_pest": "Minor — monitoring only",
        "weather": "Post-monsoon cooling"
    },
    "December": {
        "stage": "Dormancy / Bud initiation",
        "key_activities": [
            "Stress the tree slightly (reduce irrigation) to induce flowering",
            "Apply micronutrient spray",
            "Prepare for January pest pressure"
        ],
        "critical_pest": "Leaf Miner on new flushes",
        "weather": "Cool dry"
    }
}


# ════════════════════════════════════════════════════════════════
# SECTION 4 — 10 DEMO TEST SCENARIOS FOR HACKATHON DAY
# Practice these before April 20th
# ════════════════════════════════════════════════════════════════

DEMO_SCENARIOS = [
    {
        "id": 1,
        "name": "Core demo — Disease detection",
        "action": "Upload a cashew leaf image with white spots",
        "expected_output": "Powdery Mildew | MEDIUM severity | sulphur spray advice in Konkani",
        "search_terms": "cashew powdery mildew leaf photo site:google.com",
        "why_impressive": "Shows Gemini Vision identifying a real Goa disease"
    },
    {
        "id": 2,
        "name": "Core demo — Pest alert",
        "action": "Open Alerts tab, select Ponda region",
        "expected_output": "HIGH RISK alert with humidity/temp data, Powdery Mildew + Tea Mosquito Bug warnings",
        "why_impressive": "Live weather data driving real pest predictions"
    },
    {
        "id": 3,
        "name": "Voice demo — Konkani query",
        "action": "Tap mic, say 'Maka mhaka cashew plantacher kitem problem asa?'",
        "expected_output": "AI responds in Konkani with diagnostic questions",
        "why_impressive": "Shows accessibility for non-English farmers"
    },
    {
        "id": 4,
        "name": "Harvest timing question",
        "action": "Type: 'When should I harvest cashews in Goa?'",
        "expected_output": "March-April timing, look for yellow/red apple, daily collection advised",
        "why_impressive": "Contextually accurate Goa-specific advice"
    },
    {
        "id": 5,
        "name": "Trunk Borer detection",
        "action": "Upload image of cashew trunk with bore holes",
        "expected_output": "Cashew Trunk Borer | HIGH severity | kerosene injection + chlorpyrifos paste",
        "search_terms": "cashew trunk borer damage bark holes",
        "why_impressive": "Identifies Goa's most destructive pest"
    },
    {
        "id": 6,
        "name": "Nutrient deficiency",
        "action": "Upload image of yellowing cashew leaves",
        "expected_output": "Nitrogen deficiency | LOW-MED | urea foliar spray",
        "search_terms": "cashew nitrogen deficiency yellow leaves",
        "why_impressive": "Goes beyond pests — covers nutrition"
    },
    {
        "id": 7,
        "name": "Farmer profile + AI health score",
        "action": "Show farmer profile screen",
        "expected_output": "AI Health Score 88/100, badges, plantation map, soil health",
        "why_impressive": "Shows gamification and long-term engagement"
    },
    {
        "id": 8,
        "name": "Yield analytics",
        "action": "Show Yield Analytics screen",
        "expected_output": "1,240kg predicted harvest, +12.4% vs last year, Vertex AI recommendation",
        "why_impressive": "Shows predictive AI beyond just disease detection"
    },
    {
        "id": 9,
        "name": "Community forum — local context",
        "action": "Show Community Forum, point to 'Bicholim market ₹120/kg' post",
        "expected_output": "Real market prices from actual Goa locations",
        "why_impressive": "Hyper-local community intelligence — judges from Goa will recognise these places"
    },
    {
        "id": 10,
        "name": "Feni connection — the Goa hook",
        "action": "In presentation say: 'Goa's cashew isn't just food — it's the source of feni'",
        "expected_output": "Shows local cultural awareness, connects to economy",
        "why_impressive": "Judges from GDG Goa will immediately connect with this"
    }
]


# ════════════════════════════════════════════════════════════════
# SECTION 5 — IMPROVED GEMINI PROMPT ADDITIONS
# Paste these into utils/prompts.py to improve accuracy
# ════════════════════════════════════════════════════════════════

PROMPT_ENHANCEMENTS = """
ADDITIONAL CONTEXT FOR DISEASE DETECTION:
- Current season in Goa: April (peak harvest, hot dry weather 32-36°C)
- Most likely threats this time of year: Cashew Trunk Borer, Anthracnose
- Location: Goa, India — coastal humid climate
- Tree variety: Mostly local Goa selections and Vengurla hybrids

CONFIDENCE CALIBRATION:
- If image clearly shows typical symptoms → confidence 85-95%
- If symptoms are ambiguous → confidence 60-75%, mention 2 possible diagnoses
- If image quality poor → ask for better photo rather than guessing

TREATMENT PRIORITY:
- Always give the lowest-cost, most accessible treatment first
- Mention organic/neem alternatives where available
- Specify spray timing (morning/evening) — important for effectiveness
"""
