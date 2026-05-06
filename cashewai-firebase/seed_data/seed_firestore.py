"""
seed_firestore.py
Seeds the Firestore database with realistic demo data for the hackathon.
Run ONCE after Firebase is set up:
    python seed_firestore.py

Requires:
    pip install firebase-admin
    Place your Firebase service account key as 'serviceAccountKey.json'
    (Download from Firebase Console → Project Settings → Service Accounts)
"""

import firebase_admin
from firebase_admin import credentials, firestore
from datetime import datetime, timedelta
import random

# ── Init ──────────────────────────────────────────────────────
cred = credentials.Certificate("serviceAccountKey.json")
firebase_admin.initialize_app(cred)
db = firestore.client()


def seed_pest_alerts():
    """Seed realistic pest alert data for all Goa talukas."""
    print("🌱 Seeding pest alerts...")
    talukas = [
        ("Ponda", "HIGH", 84, 31.5, ["Powdery Mildew", "Tea Mosquito Bug"]),
        ("Panaji", "MEDIUM", 78, 30.2, ["Leaf Miner"]),
        ("Mapusa", "MEDIUM", 76, 29.8, ["Tea Mosquito Bug"]),
        ("Bicholim", "HIGH", 87, 32.1, ["Powdery Mildew", "Cashew Trunk Borer"]),
        ("Margao", "LOW", 70, 29.5, ["Leaf Miner"]),
        ("Quepem", "MEDIUM", 75, 30.8, ["Anthracnose"]),
        ("Canacona", "LOW", 68, 28.9, []),
        ("Verna", "MEDIUM", 77, 30.0, ["Tea Mosquito Bug"]),
        ("Pernem", "HIGH", 88, 31.8, ["Powdery Mildew"]),
        ("Sanguem", "MEDIUM", 80, 31.2, ["Cashew Trunk Borer"]),
    ]

    for taluka, risk, humidity, temp, threats in talukas:
        if risk == "HIGH":
            msg = f"⚠️ HIGH RISK in {taluka}. Humidity {humidity}%, Temp {temp}°C. Immediate action required."
        elif risk == "MEDIUM":
            msg = f"MEDIUM RISK in {taluka}. Monitor your plantation and consider preventive spray."
        else:
            msg = f"All clear in {taluka}. Conditions are favourable this week."

        db.collection("pest_alerts").add({
            "region": taluka,
            "overall_risk": risk,
            "weather": {"humidity": humidity, "temperature": temp, "rainfall": 0.0},
            "top_threats": threats,
            "alert_message": msg,
            "affected_microzones": {"HIGH": 14, "MEDIUM": 8, "LOW": 3, "SAFE": 0}[risk],
            "timestamp": firestore.SERVER_TIMESTAMP,
            "data_source": "Open-Meteo + CashewAI Rules Engine",
        })
    print(f"  ✅ {len(talukas)} taluka alerts seeded")


def seed_forum_posts():
    """Seed realistic Goa cashew farmer forum posts."""
    print("🌱 Seeding forum posts...")
    posts = [
        {
            "content": "Rising cashew nut prices in Bicholim market today. Local traders are offering ₹120/kg. Anyone seeing better rates near Panaji or Ponda?",
            "category": "Market",
            "authorName": "Suresh from Ponda",
            "authorRegion": "Ponda",
            "likes": 42,
            "comments": 15,
        },
        {
            "content": "Seeing strange white spots on the underside of cashew leaves. Could this be tea mosquito bug or something else? Using organic neem spray currently.",
            "category": "Pest Control",
            "authorName": "Anjali from Mapusa",
            "authorRegion": "Mapusa",
            "likes": 12,
            "comments": 8,
        },
        {
            "content": "Started the first batch of juice extraction! The sugar content this year is exceptional. Looking forward to a great distillation season.",
            "category": "Feni Production",
            "authorName": "Raul from Quepem",
            "authorRegion": "Quepem",
            "likes": 89,
            "comments": 24,
        },
        {
            "content": "Does anyone have contact for seasonal labor teams? Our regular group from Karnataka is delayed and we need 5 people for collection starting Monday.",
            "category": "Harvest",
            "authorName": "Manoj from Keri",
            "authorRegion": "Bicholim",
            "likes": 5,
            "comments": 2,
        },
        {
            "content": "Applied sulphur spray last week for powdery mildew and seeing great results. The flowering looks much healthier now. Thank you CashewAI for the alert!",
            "category": "Pest Control",
            "authorName": "Priya from Canacona",
            "authorRegion": "Canacona",
            "likes": 34,
            "comments": 6,
        },
        {
            "content": "What is the best time to apply NPK fertiliser this season? My trees are in Verna and the rains just started.",
            "category": "Fertilisation",
            "authorName": "Rajan from Verna",
            "authorRegion": "Verna",
            "likes": 18,
            "comments": 11,
        },
    ]

    now = datetime.now()
    for i, post in enumerate(posts):
        time_ago = now - timedelta(hours=random.choice([2, 6, 12, 24, 48]))
        db.collection("forum_posts").add({
            **post,
            "authorId": f"demo_user_{i}",
            "timestamp": time_ago,
        })
    print(f"  ✅ {len(posts)} forum posts seeded")


def seed_app_config():
    """Seed app configuration."""
    print("🌱 Seeding app config...")
    db.collection("app_config").document("general").set({
        "app_version": "1.0.0",
        "cashew_season": "peak_harvest",
        "current_month_tips": [
            "April is peak harvest season. Collect cashew apples daily.",
            "Separate apple from nut immediately to prevent fermentation.",
            "Watch for Trunk Borer in hot dry conditions.",
        ],
        "market_prices": {
            "cashew_nut_kg": 120,
            "cashew_apple_kg": 5,
            "feni_litre": 280,
        },
        "emergency_contact": "Goa Agriculture Dept: 0832-2226065",
    })
    print("  ✅ App config seeded")


def main():
    print("\n🌱 CashewAI Firestore Seed Script")
    print("=" * 40)

    try:
        seed_pest_alerts()
        seed_forum_posts()
        seed_app_config()
        print("\n✅ All seed data loaded successfully!")
        print("   Your Firestore database is ready for the hackathon demo.\n")
    except Exception as e:
        print(f"\n❌ Error: {e}")
        print("   Make sure serviceAccountKey.json is in this folder.")
        print("   Download it from: Firebase Console → Project Settings → Service Accounts\n")


if __name__ == "__main__":
    main()
