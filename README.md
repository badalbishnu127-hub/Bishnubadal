# GPVC — Girls Protection Voice Command

**YOUR VOICE. YOUR SAFETY. YOUR POWER.** · Phase 1 (MVP)

```
gpvc/
├── app/                      Flutter app (Android + iOS)
│   ├── lib/main.dart, theme.dart
│   ├── lib/l10n/strings.dart          Nepali + English
│   ├── lib/models/models.dart
│   ├── lib/data/helplines.dart        verified Nepal numbers + welfare info
│   ├── lib/services/
│   │   ├── app_state.dart             emergency workflow (check-in, countdown, send, PINs)
│   │   ├── risk_engine.dart           on-device danger scoring
│   │   ├── phrase_matcher.dart        voice commands + secret phrase
│   │   ├── voice_service.dart         speech_to_text, on-device
│   │   ├── shake_detector.dart        discreet SOS
│   │   ├── location_service.dart      GPS, battery, network
│   │   ├── sms_fallback.dart          SMS / call / map links
│   │   ├── api_client.dart            backend + Firebase anonymous auth
│   │   └── storage.dart
│   ├── lib/screens/  home, countdown, active_alert, contacts, welfare, history, settings, onboarding
│   ├── lib/widgets/sos_button.dart
│   └── test/logic_test.dart
├── backend/                  FastAPI
│   ├── app/ main, config, models, risk, emergency, notifier, policies, store, auth, firebase
│   ├── app/routes/ user.py, responder.py, admin.py
│   ├── app/static/index.html          admin dashboard
│   ├── tests/test_api.py              28 tests
│   ├── Dockerfile, requirements.txt, .env.example
├── firebase/firestore.rules
├── scripts/setup_platforms.py         creates android/ios + permissions
├── scripts/set_admin.py               grant admin role
├── .github/workflows/ci.yml           tests + builds the APK on GitHub
└── docs/ARCHITECTURE.md
```

## What works in this MVP

* Hold-to-send SOS (2 s), discreet shake SOS (3 hard shakes), voice commands
  ("GPVC help", "I need help", "Emergency", "Bachau", "Guhar", बचाउ, गुहार) and a secret phrase.
* Risk engine LOW / MEDIUM / HIGH / CRITICAL with multi-signal confirmation; scream alone never alerts.
* MEDIUM → private "Are you OK?" check-in; HIGH → cancellable countdown.
* Alert → GPS + battery + network → trusted contacts by SMS/push with a map link and a
  responder page (live location, "I'm responding", call 100 / 1145).
* No reply → automatic escalation to 2nd and 3rd tier contacts, then a final reminder.
* Offline → SMS app opens with all contacts and the message filled in.
* Safe PIN to end an alert; duress PIN that looks like a cancel but keeps the alert running.
* Welfare: verified helplines (100, 1145, 1098, 104, 102, 103, 101) with sources, legal aid,
  OCMC, counselling, safe travel, rights.
* Admin dashboard: KPIs, alerts (metadata only), false-positive rate, orgs, health, audit log.

## Run it

### 1. Backend (local)
```bash
cd backend
pip install -r requirements.txt
python -m pytest -q                       # 28 passed
GPVC_ALLOW_DEV_TOKENS=true uvicorn app.main:app --reload
# Admin dashboard: http://localhost:8000/admin/  → dev token "dev:me:admin"
```

### 2. Firebase (needs your login)
1. console.firebase.google.com → new project "gpvc".
2. Authentication → enable **Anonymous** (app) and **Email/Password** (admins).
3. Firestore → create database → publish `firebase/firestore.rules`.
4. Add an Android app `np.gpvc.gpvc` → download `google-services.json` → `app/android/app/`.
   Add an iOS app `np.gpvc.gpvc` → `GoogleService-Info.plist` → `app/ios/Runner/`.
5. Project settings → Service accounts → generate key → keep it **outside** the repo.
6. Add a web app → copy its config into `backend/app/static/config.js`.

### 3. Deploy backend (Google Cloud Run, free tier usually enough)
```bash
cd backend
gcloud run deploy gpvc-api --source . --region asia-south1 --allow-unauthenticated \
  --set-env-vars GPVC_STORE_BACKEND=firestore,GPVC_PUBLIC_BASE_URL=https://<your-url>
python3 ../scripts/set_admin.py you@example.com
```
On Cloud Run the service account gives Firestore access, so no key file is needed there.

### 4. App
```bash
python3 scripts/setup_platforms.py
cd app && flutter pub get && flutter test
flutter run --dart-define=GPVC_API=https://<your-backend-url>
flutter build apk --release --dart-define=GPVC_API=https://<your-backend-url>
```
Or push to GitHub: the CI workflow runs all tests and uploads `gpvc-apk`.
Set repository secret `GPVC_API` to your backend URL.

## Costs
* Firebase Auth/Firestore/FCM and Cloud Run: free tiers cover testing and small use.
* SMS from the server (Sparrow SMS, Nepal) is paid per message. Free alternative: keep
  `GPVC_SMS_PROVIDER=console`; the phone's own SMS app is the fallback.
* Apple Developer account (USD 99/year) is needed to put the app on iPhones; Google Play is a one-time USD 25.

## Phase 2 (next)
1. On-device audio AI: YAMNet TensorFlow Lite model for scream/distress classes (free).
2. Android foreground service for background listening (with visible notification).
3. Guardian mode: contacts with GPVC get FCM push + live map in-app.
4. Nepali speech model check per device; offline keyword spotting (Vosk, free).
5. Real-device test matrix: battery drain, GPS loss, airplane mode, permission denial.

See `docs/ARCHITECTURE.md` for the design, privacy rules and OS limits.
