# Firebase Setup Guide — CashewAI
# Complete this in order. Takes ~20 minutes total.
# ================================================================

## STEP 1 — Create Firebase Project (5 min)

1. Go to https://console.firebase.google.com
2. Click "Add project"
3. Project name: cashewai-greensynapse
4. Disable Google Analytics (not needed)
5. Click "Create project"

---

## STEP 2 — Add Android App (5 min)

1. In Firebase Console, click the Android icon (</>)
2. Android package name: com.greensynapse.cashewai
   (If your package is different, check android/app/build.gradle → applicationId)
3. App nickname: CashewAI Android
4. Click "Register app"
5. DOWNLOAD google-services.json
6. Move it to: your_flutter_project/android/app/google-services.json
7. Click Next → Next → Continue to console

---

## STEP 3 — Enable Phone Authentication (2 min)

1. In Firebase Console → Build → Authentication
2. Click "Get started"
3. Click "Phone" under Sign-in providers
4. Toggle Enable → Save

---

## STEP 4 — Create Firestore Database (3 min)

1. Build → Firestore Database
2. Click "Create database"
3. Select "Start in test mode" (we'll add rules before launch)
4. Choose region: asia-south1 (Mumbai — closest to Goa)
5. Click "Enable"

---

## STEP 5 — Set Firestore Security Rules (2 min)

1. In Firestore → Rules tab
2. Replace everything with the contents of:
   firestore_rules/firestore.rules
3. Click "Publish"

---

## STEP 6 — Enable Firebase Storage (2 min)

1. Build → Storage
2. Click "Get started"
3. Start in test mode → Next
4. Same region: asia-south1
5. Click "Done"

---

## STEP 7 — Set Storage Rules (1 min)

1. Storage → Rules tab
2. Replace with contents of: storage_rules/storage.rules
3. Click "Publish"

---

## STEP 8 — Get Service Account Key (for seed script) (2 min)

1. Project Settings (gear icon) → Service Accounts tab
2. Click "Generate new private key"
3. Download the JSON file
4. Rename it to: serviceAccountKey.json
5. Move it to: cashewai-firebase/seed_data/serviceAccountKey.json
   ⚠️  NEVER commit this file to git

---

## STEP 9 — Seed the database (2 min)

In terminal, from cashewai-firebase/seed_data folder:

  pip install firebase-admin
  python seed_firestore.py

This loads:
- Pest alert data for all 10 Goa talukas
- 6 realistic community forum posts (Goa farmer names)
- App configuration and market prices

---

## STEP 10 — Connect Flutter to Firebase (3 min)

Option A — FlutterFire CLI (recommended):
  npm install -g firebase-tools
  dart pub global activate flutterfire_cli
  cd your_flutter_project
  flutterfire configure

This automatically:
- Detects your Firebase project
- Generates lib/firebase_options.dart
- Configures Android and iOS

Option B — Manual:
  Copy google-services.json to android/app/ (already done in Step 2)
  Add to android/build.gradle (project level):
    classpath 'com.google.gms:google-services:4.4.0'
  Add to android/app/build.gradle (app level):
    apply plugin: 'com.google.gms.google-services'

---

## STEP 11 — Initialize Firebase in Flutter

In lib/main.dart, add:

  import 'package:firebase_core/firebase_core.dart';
  import 'firebase_options.dart';

  void main() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(const MyApp());
  }

---

## STEP 12 — Add service files to Flutter project

Copy these files from flutter_firebase/ to your Flutter project:
  flutter_firebase/firebase_auth_service.dart  → lib/services/
  flutter_firebase/firestore_service.dart      → lib/services/
  flutter_firebase/storage_service.dart        → lib/services/

(api_service.dart and voice_service.dart were already in the backend zip)

---

## STEP 13 — Final check

Run in your Flutter project:
  flutter pub get
  flutter run

The app should:
✅ Show splash screen
✅ Load login screen
✅ Accept phone number and send OTP
✅ Log in and show home screen
✅ Load pest alert for Ponda region (from Firestore)
✅ Load forum posts from Firestore

---

## DONE ✅

Your Firebase is fully connected.
Now Prathiksha integrates the API service (from backend zip)
and the full flow works end to end.

---

## Quick Firebase Console links (bookmark these)
Authentication:  https://console.firebase.google.com/project/cashewai-greensynapse/authentication
Firestore:       https://console.firebase.google.com/project/cashewai-greensynapse/firestore
Storage:         https://console.firebase.google.com/project/cashewai-greensynapse/storage
