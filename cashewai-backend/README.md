# CashewAI Backend
**Team GreenSynapse | GDG Goa Agrithon 2026**

---

## What this does
Three AI endpoints that power the CashewAI Flutter app:

| Endpoint | What it does |
|---|---|
| `POST /diagnose` | Sends a cashew plant photo to Gemini Vision → returns disease name, severity, treatment in Konkani |
| `GET /pest-alert?region=Ponda` | Gets live weather from Open-Meteo → returns pest outbreak risk for any Goa taluka |
| `POST /chat` | Sends a message (Konkani/Hindi/English) to Gemini 1.5 → returns farming advice |

---

## Setup (do this once — ~5 minutes)

### Step 1 — Get your Gemini API key (free)
1. Go to https://aistudio.google.com/app/apikey
2. Click **Create API key**
3. Copy the key (looks like `AIza...`)

### Step 2 — Install ngrok (free)
1. Go to https://ngrok.com/download
2. Download for your OS and unzip it
3. Put `ngrok` (or `ngrok.exe`) in the same folder as this project
   OR add it to your system PATH

### Step 3 — Run the setup
**Mac / Linux:**
```bash
cd cashewai-backend
chmod +x setup.sh
./setup.sh
```

**Windows:**
```
cd cashewai-backend
setup_windows.bat
```

This will:
- Create a Python virtual environment
- Install all dependencies
- Create a `.env` file

### Step 4 — Add your API key
Open `.env` in any text editor and replace:
```
GEMINI_API_KEY=your_gemini_api_key_here
```
with your actual key:
```
GEMINI_API_KEY=AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

---

## Running the server

Every time you want to start the backend:

```bash
# Mac/Linux — activate venv first
source venv/bin/activate
python run.py

# Windows
venv\Scripts\activate
python run.py
```

You'll see output like:
```
✅  Gemini API key loaded (AIzaSy...xxxx)
🔗  Starting ngrok tunnel...

========================================
  PUBLIC URL (for Flutter app):
  https://abc123.ngrok.io
========================================

  Paste this in flutter_integration/api_service.dart:
  static const String baseUrl = 'https://abc123.ngrok.io';
```

**Share that URL with Prathiksha (Flutter dev) immediately.**

---

## Testing everything works

In a second terminal (with venv activated):
```bash
python test_endpoints.py
```

All 6 tests should pass. If Gemini key isn't set, they still pass in fallback mode.

---

## Giving the URL to Prathiksha (Flutter integration)

In the Flutter project, open `lib/services/api_service.dart` and update:
```dart
static const String baseUrl = 'https://your-ngrok-url.ngrok.io';
```

The URL changes every time you restart ngrok. On hackathon day, start the server
once and keep it running. The URL is also saved to `ngrok_url.txt`.

---

## Fallback mode (for bad internet on hackathon day)

If internet is slow or Gemini is down, set in `.env`:
```
USE_FALLBACK=true
```

The server returns realistic pre-saved responses so the demo still works perfectly.

---

## Project structure
```
cashewai-backend/
├── main.py                    ← FastAPI app entry point
├── run.py                     ← One-command launcher (server + ngrok)
├── requirements.txt           ← Python dependencies
├── .env.example               ← Config template (copy to .env)
├── setup.sh                   ← Mac/Linux setup
├── setup_windows.bat          ← Windows setup
├── test_endpoints.py          ← Test all endpoints
│
├── routes/
│   ├── diagnose.py            ← POST /diagnose (Gemini Vision)
│   ├── pest_alert.py          ← GET /pest-alert (weather + rules)
│   ├── chat.py                ← POST /chat (Gemini 1.5)
│   └── health.py              ← GET /health
│
├── utils/
│   ├── gemini_client.py       ← Gemini API initialisation
│   ├── pest_engine.py         ← Weather fetch + pest rules
│   └── prompts.py             ← All Gemini prompts (Neha edits here)
│
├── fallback_responses/
│   └── responses.py           ← Pre-saved demo responses
│
└── flutter_integration/
    ├── api_service.dart        ← Drop into Flutter lib/services/
    └── voice_service.dart      ← Drop into Flutter lib/services/
```

---

## Who does what

| Person | Task |
|---|---|
| **Sana** | Run backend, add API key, share ngrok URL, test endpoints |
| **Prathiksha** | Add api_service.dart and voice_service.dart to Flutter, update baseUrl |
| **Jiya** | Set up Firebase Auth + Storage (see Firebase section below) |
| **Neha** | Edit `utils/prompts.py` to improve disease detection accuracy |

---

## Firebase setup (Jiya's task)

1. Go to https://console.firebase.google.com
2. Create project "cashewai-greensynapse"
3. Add Android app (use Flutter's package name)
4. Download `google-services.json` → put in `android/app/`
5. Enable Authentication → Phone (for OTP login)
6. Enable Firestore Database (for farmer profiles)
7. Enable Storage (for image uploads)

Firebase packages to add to `pubspec.yaml`:
```yaml
firebase_core: ^3.3.0
firebase_auth: ^5.1.4
cloud_firestore: ^5.2.1
firebase_storage: ^12.1.3
```

---

## API documentation
When server is running: http://localhost:8000/docs
(Swagger UI — you can test all endpoints directly in browser)
