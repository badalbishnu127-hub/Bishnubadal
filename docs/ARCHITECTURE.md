# GPVC — System Architecture

```
┌──────────────────────── Phone (Flutter, Android + iOS) ────────────────────────┐
│  UI: Home (SOS, status) · Contacts · Welfare · History · Settings (NE / EN)     │
│                                                                                 │
│  VoiceService ──► PhraseMatcher ─┐                                              │
│  (OS speech engine, on-device)   ├─► RiskEngine (LOW/MEDIUM/HIGH/CRITICAL)      │
│  ShakeDetector (accelerometer) ──┘        │                                     │
│                                           ▼                                     │
│                         AppState emergency workflow                             │
│   MEDIUM → "Are you OK?" check-in (30 s) → countdown                            │
│   HIGH/CRITICAL → cancellable countdown → send                                  │
│   Manual hold / shake / secret phrase → send immediately                        │
│                                           │                                     │
│      online ──► FastAPI  /v1/alerts       │  offline ──► SMS app pre-filled     │
│      LocationService stream ──► /v1/alerts/{id}/location (every 15 m moved)     │
│      Safe PIN resolves · Duress PIN fakes a cancel, alert keeps running         │
└─────────────────────────────────────────────────────────────────────────────────┘
                     │ Firebase ID token (anonymous auth)
                     ▼
┌──────────────────────────── Backend (Python FastAPI) ───────────────────────────┐
│  auth.py      verify Firebase token; admin = custom claim role=admin            │
│  risk.py      same fusion algorithm — server re-checks phone's decision         │
│  emergency.py create → notify tier 1 → ack link → escalate tier 2 → 3 → final   │
│  notifier.py  FCM push · SMS provider (console / Sparrow SMS Nepal)             │
│  policies.py  per-country numbers + escalation; NEVER auto-contacts police      │
│  routes/      user · responder pages (/r/{id}/{token}) · admin (metadata only)  │
│  store.py     Firestore (prod) / memory (dev, tests)                            │
│  Background loop: escalation every 30 s, location purge after N days            │
└─────────────────────────────────────────────────────────────────────────────────┘
                     │
        Firestore: alerts/ · audit/ · support_orgs/   (client access denied by rules)

Trusted contact (no app needed): gets SMS → opens /r/{alert}/{token} → live map,
"I'm responding" button, call Police 100 / Women 1145 buttons.
```

## Risk levels

| Level | Meaning | Action |
|---|---|---|
| LOW | Normal sound/conversation | Nothing |
| MEDIUM | One weak indicator (e.g. scream only) | Private "Are you OK?" check-in |
| HIGH | ≥2 indicators, or repeated HELP, or a voice command | Countdown, then alert |
| CRITICAL | ≥3 strong indicators, SOS button, shake, secret phrase | Alert |

A scream or loud noise alone is capped at MEDIUM. Thresholds live in `risk.py` / `risk_engine.dart`.

## Privacy by design

* Audio is processed by the phone's speech engine; GPVC stores and uploads no audio.
* Contacts, settings and history live on the phone; they go to the server only inside an alert.
* Location is sent only while an alert is open; purged `GPVC_LOCATION_RETENTION_DAYS` after it closes.
* Admin API returns alert metadata only (no locations, phone numbers or names).
* Every alert, acknowledgement, status change and admin change is written to `audit/`.
* "Delete all my data" wipes the phone and the user's server alerts.

## Operating-system limits and what GPVC does instead

| Wanted | Limit | GPVC MVP does |
|---|---|---|
| Always-on background listening | Android needs a foreground service + visible notification; iOS only continues audio that started in the foreground | Android foreground service; iOS audio background mode (restart needs the app opened once) |
| Send SMS silently | iOS never allows; Play Store only for default SMS apps | Server sends SMS (Sparrow); offline opens SMS app pre-filled, one tap |
| Place a call automatically | Both OSes require a user tap | Opens the dialer for the first contact (setting) |
| Auto-call police | Spec forbids acting on uncertain AI | Never; police/1145 buttons for the user and contacts |
