# AMBULINK — *Every Second Saves a Life.*

Ambulance booking and dispatch for Nepal: patients request an ambulance and mark the patient's
condition (Normal / Medium / **Critical**). Verified drivers nearby receive the request, critical
requests first, and the patient can follow the ambulance live. Administrators verify drivers and
monitor emergencies from a web dashboard.

> AMBULINK is a coordination tool, not a medical service or diagnosis system, and it cannot guarantee
> that an ambulance is available or how quickly one arrives. In a life-threatening emergency call
> **102** (ambulance) or **100** (police). The app shows this option on every critical request.

| Folder | What |
|---|---|
| `app/` | Flutter app (Android + iOS), patient and driver modes, English + नेपाली |
| `functions/` | Cloud Functions (TypeScript): booking, priority dispatch, trip flow, cash payments, admin operations |
| `admin/` | Admin web dashboard (React + Vite), deployed to Firebase Hosting |
| `firestore.rules`, `storage.rules`, `firestore.indexes.json` | security rules and indexes |
| `scripts/` | `set-admin.mjs` (grant admin access), `generate_icons.py` (app icons) |
| `docs/` | [SETUP](docs/SETUP.md) (credentials, deploy, APK/iOS builds), [ARCHITECTURE](docs/ARCHITECTURE.md), [TESTING](docs/TESTING.md) |

Quick start: follow [docs/SETUP.md](docs/SETUP.md). The repository contains no credentials; the
setup guide lists exactly which Firebase, Google Maps and Apple items you need to create.

Payments: cash on completion, recorded by the driver. The payment layer has a provider interface so
eSewa/Khalti can be added later with server-side verification.
