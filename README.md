# CashewAI - Smart Cashew Farming Assistant for Goa

An AI-powered mobile and web application designed to help cashew farmers in Goa with disease detection, pest alerts, weather insights, irrigation recommendations, and community support.

**Created by Team GreenSynapse**

---

## Table of Contents

- [Features](#features)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Backend Setup](#backend-setup)
- [Flutter App Setup](#flutter-app-setup)
  - [Run on Chrome (Web)](#run-on-chrome-web)
  - [Run on Android Phone](#run-on-android-phone)
- [Environment Variables](#environment-variables)
- [Firebase Setup](#firebase-setup)
- [Troubleshooting](#troubleshooting)
- [API Endpoints](#api-endpoints)

---

## Features

### Core Features

| Feature | Description |
|---------|-------------|
| **Crop Disease Detection** | Scan cashew leaves/plants using camera or gallery, get AI-powered diagnosis with treatment steps in English and Konkani |
| **AI Saathi Chatbot** | Multi-language conversational assistant (Konkani, Hindi, English) with voice input/output support |
| **Pest Risk Alerts** | Live weather-based pest risk calculations using ICAR agronomic rules for Goa talukas |
| **Weather Dashboard** | Real-time weather data and 7-day forecast from Open-Meteo API |
| **Water Tracker** | Orchard profile management, irrigation recommendations, logging, and watering streaks |
| **Community Forum** | Connect with farmers across Goa, share posts, like and comment |
| **Market Prices** | View cashew market prices across different markets in Goa |

### Language Support

- **Konkani (Roman script)** - Primary local language
- **Hindi** - National language
- **English** - International language
- **Voice TTS/STT** - Text-to-speech and speech-to-text in Konkani

---

## Tech Stack

### Frontend (Flutter)
- **Flutter 3.x** - Cross-platform framework
- **Dart** - Programming language
- **Provider** - State management
- **Google Fonts (Manrope)** - Typography
- **Flutter Animate** - Animations
- **Flutter TTS** - Text-to-speech
- **Speech to Text** - Voice input
- **Image Picker** - Camera/gallery access
- **Shared Preferences** - Local storage
- **HTTP** - API calls

### Backend (Python)
- **FastAPI** - Modern web framework
- **Google Gemini 1.5 Flash** - AI model for chat and vision
- **Uvicorn** - ASGI server
- **Pyngrok** - Public tunnel for local development
- **Pillow (PIL)** - Image processing
- **Open-Meteo API** - Weather data

### Firebase (Configured, Integration Pending)
- **Firebase Auth** - Phone authentication
- **Cloud Firestore** - Database
- **Firebase Storage** - Image uploads

---

## Project Structure

```
CashewAI_Project/
|
|-- cashew_ai/                    # Flutter app
|   |-- lib/
|   |   |-- main.dart             # App entry point, routes
|   |   |-- screens/              # UI screens
|   |   |   |-- home_screen.dart
|   |   |   |-- scan_crop_screen.dart
|   |   |   |-- ai_saathi_screen.dart
|   |   |   |-- pest_alert_screen.dart
|   |   |   |-- weather_screen.dart
|   |   |   |-- water_tracker_screen.dart
|   |   |   |-- forum_screen.dart
|   |   |   |-- baazar_bhav_screen.dart
|   |   |   |-- login_screen.dart
|   |   |   |-- profile_screen.dart
|   |   |   |-- splash_screen.dart
|   |   |   |-- diagnosis_screen.dart
|   |   |-- providers/            # State management
|   |   |   |-- app_provider.dart
|   |   |   |-- weather_provider.dart
|   |   |   |-- water_tracker_provider.dart
|   |   |   |-- speech_provider.dart
|   |   |-- services/             # Business logic
|   |   |   |-- api_service.dart
|   |   |   |-- voice_service.dart
|   |   |   |-- app_init_service.dart
|   |   |-- models/               # Data models
|   |   |   |-- water_model.dart
|   |   |-- theme/                # App theming
|   |   |   |-- app_theme.dart
|   |   |-- widgets/              # Reusable widgets
|   |-- android/                  # Android-specific config
|   |   |-- app/build.gradle.kts
|   |   |-- settings.gradle.kts
|   |-- pubspec.yaml              # Dependencies
|   |-- assets/
|   |   |-- images/
|
|-- cashewai-backend/             # Python backend
|   |-- main.py                   # FastAPI app setup
|   |-- run.py                    # Server launcher with ngrok
|   |-- routes/
|   |   |-- chat.py               # AI Saathi chat endpoint
|   |   |-- diagnose.py           # Disease detection endpoint
|   |   |-- pest_alert.py         # Pest risk calculation
|   |-- utils/
|   |   |-- gemini_client.py      # Gemini API client
|   |   |-- prompts.py            # AI prompts
|   |   |-- pest_engine.py        # Pest risk rules
|   |-- fallback_responses/
|   |   |-- responses.py          # Fallback data
|   |-- requirements.txt          # Python dependencies
|   |-- .env                      # Environment variables
|
|-- README.md                     # This file
```

---

## Prerequisites

### For Backend
- **Python 3.10+** installed
- **pip** (Python package manager)
- **ngrok account** (free tier works) - [Sign up here](https://ngrok.com/)
- **Google Gemini API key** - [Get here](https://aistudio.google.com/app/apikey)

### For Flutter
- **Flutter SDK 3.x** - [Install guide](https://docs.flutter.dev/get-started/install)
- **Chrome browser** (for web)
- **Android Studio** (for Android development)
- **Android device** with USB debugging enabled (for physical device testing)
- **USB cable** (for connecting Android device)

### For Firebase (Optional - Currently Pending)
- **Firebase project** - [Create here](https://console.firebase.google.com/)
- **FlutterFire CLI** - For generating Firebase configuration

---

## Backend Setup

### Step 1: Navigate to Backend Directory

```powershell
cd c:\Users\91951\OneDrive\Desktop\CashewAI_Project\cashewai-backend
```

### Step 2: Create Virtual Environment

```powershell
python -m venv venv
```

### Step 3: Activate Virtual Environment

**Windows PowerShell:**
```powershell
.\venv\Scripts\Activate.ps1
```

**Windows CMD:**
```cmd
.\venv\Scripts\activate.bat
```

### Step 4: Install Dependencies

```powershell
pip install -r requirements.txt
```

### Step 5: Create `.env` File

Create a file named `.env` in the `cashewai-backend` folder:

```env
GEMINI_API_KEY=your_gemini_api_key_here
NGROK_AUTH_TOKEN=your_ngrok_auth_token_here
USE_FALLBACK=false
```

- **GEMINI_API_KEY**: Get from [Google AI Studio](https://aistudio.google.com/app/apikey)
- **NGROK_AUTH_TOKEN**: Get from [ngrok dashboard](https://dashboard.ngrok.com/get-started/your-authtoken)

### Step 6: Run the Backend

```powershell
python run.py
```

You should see output like:
```
========================================
  PUBLIC URL (for Flutter app):
  https://conrad-ruffed-maladroitly.ngrok-free.dev
========================================
```

**Important:** Copy this ngrok URL - you'll need it for the Flutter app!

### Step 7: Verify Backend is Running

Open your browser and go to:
```
https://your-ngrok-url.ngrok-free.dev/health
```

You should see:
```json
{"status": "healthy", "mode": "live"}
```

---

## Flutter App Setup

### Step 1: Navigate to Flutter Directory

```powershell
cd c:\Users\91951\OneDrive\Desktop\CashewAI_Project\cashew_ai
```

### Step 2: Install Dependencies

```powershell
flutter pub get
```

### Step 3: Update Backend URL

Open `lib/services/api_service.dart` and update the `baseUrl`:

```dart
static const String baseUrl = 'https://your-ngrok-url.ngrok-free.dev';
```

**Replace `your-ngrok-url` with the actual URL from the backend terminal.**

---

### Run on Chrome (Web)

#### Step 1: Enable Web Support (First Time Only)

```powershell
flutter config --enable-web
```

#### Step 2: Run on Chrome

```powershell
flutter run -d chrome
```

Or with hot reload:
```powershell
flutter run -d chrome --hot
```

#### Notes for Web:
- Firebase is **disabled on web** by default (see `main.dart`)
- Some features like camera may have limitations on web
- Use Chrome for best compatibility

---

### Run on Android Phone

#### Step 1: Enable Developer Options on Your Phone

1. Go to **Settings** > **About phone**
2. Tap **Build number** 7 times
3. Go back to **Settings** > **Developer options**
4. Enable **USB debugging**
5. Enable **Install via USB** (if available)

#### Step 2: Connect Your Phone

1. Connect your phone to PC via USB cable
2. Accept the USB debugging prompt on your phone
3. Select **File transfer** or **PTP** mode when prompted

#### Step 3: Verify Device is Connected

```powershell
flutter devices
```

You should see your phone listed, e.g.:
```
RZCX50G20XP (mobile)  Android 13
```

#### Step 4: Run the App

```powershell
flutter run -d <device_id>
```

Or simply:
```powershell
flutter run
```

(If only one device is connected, Flutter will use it automatically)

#### Step 5: Accept Permissions

When the app launches, accept:
- Camera permission (for scanning)
- Microphone permission (for voice input)
- Storage permission (for gallery access)

---

### Build APK for Distribution

To create an APK file that can be shared:

```powershell
flutter build apk --release
```

The APK will be at:
```
build\app\outputs\flutter-apk\app-release.apk
```

---

## Environment Variables

### Backend `.env` File

| Variable | Required | Description |
|----------|----------|-------------|
| `GEMINI_API_KEY` | Yes | Google Gemini API key for AI features |
| `NGROK_AUTH_TOKEN` | Yes | ngrok authentication token for public URL |
| `USE_FALLBACK` | No | Set to `true` to use offline fallback data |

### Getting API Keys

#### Google Gemini API Key
1. Go to [Google AI Studio](https://aistudio.google.com/app/apikey)
2. Sign in with your Google account
3. Click **Create API Key**
4. Copy the key

**Note:** Free tier has limits:
- 20 requests per day per model
- Rate limits may apply

#### ngrok Auth Token
1. Sign up at [ngrok.com](https://ngrok.com/)
2. Go to [Dashboard](https://dashboard.ngrok.com/get-started/your-authtoken)
3. Copy your auth token

---

## Firebase Setup

Firebase is **configured but not fully integrated**. Here's how to complete the setup:

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **Add project**
3. Name it `cashewai-greensynapse`
4. Disable Google Analytics (optional)
5. Click **Create project**

### Step 2: Add Android App

1. In Firebase console, click **Add app** > **Android**
2. Enter package name: `com.cashewai.cashew_ai`
3. Download `google-services.json`
4. Place it in `cashew_ai/android/app/google-services.json`

### Step 3: Install FlutterFire CLI

```powershell
dart pub global activate flutterfire_cli
```

### Step 4: Generate Firebase Options

```powershell
cd c:\Users\91951\OneDrive\Desktop\CashewAI_Project\cashew_ai
flutterfire configure
```

This will generate `lib/firebase_options.dart`.

### Step 5: Enable Firebase Services

In Firebase Console:
1. Go to **Authentication** > Enable **Phone** sign-in
2. Go to **Firestore Database** > Create database (region: `asia-south1`)
3. Go to **Storage** > Enable for image uploads

---

## Troubleshooting

### Common Issues

#### 1. "Gemini chat error: 429 Quota exceeded"

**Cause:** You've hit the free tier limit (20 requests/day)

**Solution:**
- Wait 24 hours for quota reset
- Or upgrade to paid Gemini API plan
- The app will show fallback responses when quota is exceeded

---

#### 2. "Lost connection to device" on Android

**Cause:** USB connection issue or app crash

**Solution:**
- Reconnect USB cable
- Try a different USB port
- Run `flutter devices` to verify connection
- Check if USB debugging is still enabled

---

#### 3. "FirebaseOptions cannot be null" error

**Cause:** Firebase not configured for web

**Solution:** Firebase is disabled on web by default. For mobile:
- Ensure `google-services.json` is in `android/app/`
- Run `flutterfire configure` to generate options

---

#### 4. "/diagnose returns 400 Bad Request"

**Cause:** Image format not recognized

**Solution:** Backend now accepts:
- `image/jpeg`
- `image/png`
- `image/webp`
- `image/jpg`
- `application/octet-stream`

If still failing, ensure image is under 10MB.

---

#### 5. "ngrok URL changed"

**Cause:** ngrok free tier URLs change on restart

**Solution:**
1. Check the new URL in backend terminal
2. Update `api_service.dart` with new URL
3. Restart the Flutter app

---

#### 6. "Gradle build failed" on Android

**Cause:** Missing or incorrect Gradle configuration

**Solution:**
```powershell
cd cashew_ai/android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

---

#### 7. AI Saathi responds in wrong language

**Cause:** Language toggle not being sent correctly

**Solution:**
- Ensure you're tapping the language chip before sending message
- Check backend logs for `[DEBUG] Received language:`
- Restart backend if changes were made to `chat.py`

---

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/health` | GET | Check server status |
| `/diagnose` | POST | Upload image for disease detection |
| `/chat` | POST | Send message to AI Saathi |
| `/pest-alert` | GET | Get pest risk alerts by region |
| `/docs` | GET | Swagger API documentation |

### Example Requests

#### Health Check
```bash
curl https://your-ngrok-url.ngrok-free.dev/health
```

#### Pest Alert
```bash
curl https://your-ngrok-url.ngrok-free.dev/pest-alert?region=Ponda
```

#### Chat
```bash
curl -X POST https://your-ngrok-url.ngrok-free.dev/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "My cashew leaves have white spots", "language": "konkani"}'
```

#### Diagnose
```bash
curl -X POST https://your-ngrok-url.ngrok-free.dev/diagnose \
  -F "file=@leaf_image.jpg" \
  -F "language=english"
```

---

## Development Notes

### Design System

- **Background:** Cream `#FDF6F0`
- **Primary Dark Green:** `#1B3A2D`
- **Accent Green:** `#2C5F2D`
- **Gold:** `#D4A017`
- **Font:** Google Manrope
- **Card Radius:** 24px

### Pest Risk Rules (ICAR-based)

The pest engine considers:
- Temperature
- Humidity
- Rainfall
- Wind speed
- Month/season
- Taluka-specific thresholds

### Supported Goa Talukas

- Ponda
- Bicholim
- Sattari
- Dharbandora
- Quepem
- Canacona
- Sanguem
- Tiswadi
- Mormugao
- Salcete
- Bardez
- Pernem

---

## Team

**Team GreenSynapse**

---

## License

This project is for educational purposes as part of a hackathon submission.

---

## Quick Start Checklist

### Backend
- [ ] Python 3.10+ installed
- [ ] Virtual environment created and activated
- [ ] Dependencies installed (`pip install -r requirements.txt`)
- [ ] `.env` file created with API keys
- [ ] Backend running (`python run.py`)
- [ ] ngrok URL noted

### Flutter
- [ ] Flutter SDK installed
- [ ] Dependencies installed (`flutter pub get`)
- [ ] Backend URL updated in `api_service.dart`
- [ ] Device connected (for Android) or Chrome available (for web)
- [ ] App running (`flutter run`)

### Firebase (Optional)
- [ ] Firebase project created
- [ ] Android app added to Firebase
- [ ] `google-services.json` placed in `android/app/`
- [ ] FlutterFire CLI installed
- [ ] `firebase_options.dart` generated

---

**Happy Farming!**
