# AMBULINK – setup, credentials and builds

This repository contains **no credentials**. Everything below must be created by the project owner
in their own Google/Firebase/Apple accounts. Nothing secret goes into the mobile app: the app only
contains *public client identifiers* (Firebase config, restricted Maps keys), and all privileged
work runs in Cloud Functions.

## 1. What you need (access checklist)

| # | Item | Where | Used by |
|---|------|-------|---------|
| 1 | Firebase project on the **Blaze** (pay-as-you-go) plan | console.firebase.google.com | Cloud Functions, Cloud Tasks and scheduled functions require Blaze |
| 2 | Firestore database, region **asia-south1** (Mumbai, closest to Nepal) | Firebase → Firestore | all data; functions are deployed to the same region |
| 3 | Authentication providers: **Phone** and **Google** enabled (and **Email/Password** for admin accounts) | Firebase → Authentication → Sign-in method | app login, admin dashboard login |
| 4 | Cloud Storage bucket | Firebase → Storage | driver documents, profile photos |
| 5 | Android app `com.ambulink.app` registered, with your **SHA-1 and SHA-256** fingerprints (debug + release + Play App Signing) → download **google-services.json** | Firebase → Project settings | Android Firebase, phone auth (Play Integrity), Google sign-in |
| 6 | iOS app `com.ambulink.app` registered → download **GoogleService-Info.plist** | Firebase → Project settings | iOS Firebase |
| 7 | **APNs authentication key** (.p8) uploaded to Firebase Cloud Messaging | Apple Developer → Keys, then Firebase → Cloud Messaging | push notifications on iOS, silent push for iOS phone auth |
| 8 | Web app registered in Firebase → its config values | Firebase → Project settings → Web app | admin dashboard |
| 9 | Google Maps **Android** key (Maps SDK for Android), restricted to package + SHA-1 | Google Cloud Console → APIs & Services → Credentials | map in Android app |
| 10 | Google Maps **iOS** key (Maps SDK for iOS), restricted to bundle ID | same | map in iOS app |
| 11 | *(optional)* **Routes API** key, restricted to the Routes API, kept server-side | same | road distance/ETA in functions; without it an approximate estimate is shown and labelled as such |
| 12 | **OAuth Web client ID** (auto-created when Google sign-in is enabled) | Google Cloud → Credentials ("Web client (auto created by Google Service)") | `GOOGLE_SERVER_CLIENT_ID` for Google sign-in on Android |
| 13 | Apple Developer account (Team ID, signing) and a Mac with Xcode | developer.apple.com | iOS builds |
| 14 | Android upload keystore | you create it (see §6) | signed release APK/AAB |

Also enable in Google Cloud for the project: **Cloud Functions, Cloud Build, Artifact Registry,
Cloud Tasks, Cloud Scheduler, Eventarc** (the Firebase CLI offers to enable them on first deploy) and,
for SMS OTP, check Firebase's phone-auth SMS region policy allows **Nepal (+977)**.

Legal/business items only you can decide (not technical blockers, but needed before launch):
privacy policy and terms of service URLs, your support phone/email, operating permission for an
ambulance coordination service in Nepal, agreement with ambulance operators about tariffs, and
whether to integrate with the 102 service.

## 2. Tooling

- Flutter 3.50+ (Dart 3.14), Android Studio / Android SDK 36, JDK 17
- Xcode 26+ and CocoaPods/SwiftPM on macOS (iOS only)
- Node.js 22, `npm i -g firebase-tools` (or use `functions/node_modules/.bin/firebase`)

## 3. Firebase project

```bash
cp .firebaserc.example .firebaserc         # put your project id in it
firebase login
cd functions && npm ci && cd ..
cd admin && npm ci && cd ..

# optional server-side Routes key (never in the app)
cp functions/.env.example functions/.env.<your-project-id>   # fill GOOGLE_ROUTES_API_KEY

firebase deploy --only firestore:rules,firestore:indexes,storage,functions
```

Index builds take a few minutes after the first deploy.

### Create the first administrator

Admins are ordinary Firebase Auth users with the custom claim `admin: true`. Run on a trusted
machine with credentials for the project (service-account JSON or `gcloud auth application-default login`);
**never** put a service account in the app or the repo.

```bash
cd functions
export GOOGLE_APPLICATION_CREDENTIALS=/secure/path/service-account.json
node ../scripts/set-admin.mjs --project <project-id> --email you@example.org --create
# later: --revoke to remove access
```

Then sign in to the dashboard. Add at least one **service area** (e.g. Kathmandu Valley,
27.7172, 85.3240, 25 km) before drivers register, and review the **tariffs** page.

## 4. Admin dashboard

```bash
cd admin
cp .env.example .env.local      # paste the Firebase *web app* config
npm run build                   # → admin/dist
firebase deploy --only hosting
```

Add your hosting domain to Firebase → Authentication → Settings → Authorized domains (done
automatically for `*.web.app`).

## 5. Mobile app configuration

Place the Firebase files (both are git-ignored):

- `app/android/app/google-services.json`
- `app/ios/Runner/GoogleService-Info.plist` (add it to the Runner target in Xcode)

Maps keys:

- Android: add `MAPS_API_KEY=...` to `app/android/local.properties` (or export it as an env var in CI).
- iOS: `cp app/ios/Flutter/Secrets.xcconfig.example app/ios/Flutter/Secrets.xcconfig` and fill
  `MAPS_API_KEY`, `GOOGLE_IOS_CLIENT_ID` (`CLIENT_ID` in GoogleService-Info.plist) and
  `GOOGLE_REVERSED_CLIENT_ID` (`REVERSED_CLIENT_ID`).

In Xcode → Runner → Signing & Capabilities: set your Team, keep **Push Notifications** and
**Background Modes** (Location updates, Remote notifications). For App Store builds set
`aps-environment` to `production` in `Runner/Runner.entitlements` (or let Xcode manage it).

Build-time options (`--dart-define`):

| Name | Default | Purpose |
|------|---------|---------|
| `GOOGLE_SERVER_CLIENT_ID` | — | OAuth **Web** client ID; required for Google sign-in on Android |
| `SUPPORT_PHONE`, `SUPPORT_EMAIL` | — / hiboshobdl@gmail.com | shown on the Help screen |
| `FUNCTIONS_REGION` | `asia-south1` | must match the deployed functions |
| `USE_EMULATORS`, `EMULATOR_HOST` | `false`, `10.0.2.2` | local development against emulators |

Put them in a file such as `app/config/prod.json` (git-ignore it if you prefer) and pass
`--dart-define-from-file=config/prod.json`.

Without the Firebase files the app starts and shows a "configuration missing" screen instead of
crashing.

## 6. Building

### Android APK / App Bundle

```bash
cd app
flutter pub get
flutter build apk --release --dart-define-from-file=config/prod.json
#   → build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release --dart-define-from-file=config/prod.json   # for Play Store
```

Release signing: create a keystore and `app/android/key.properties` (git-ignored):

```bash
keytool -genkey -v -keystore ~/ambulink-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=/home/you/ambulink-upload.jks
```

Without `key.properties` the release build is signed with the debug key (fine for testing,
not for the Play Store). Add the keystore's SHA-1/SHA-256 to Firebase (and the Play App Signing
key's after uploading to Play), otherwise phone OTP and Google sign-in fail.

### iOS

On macOS: `cd app && flutter build ipa --release --dart-define-from-file=config/prod.json`, or
open `ios/Runner.xcworkspace` and Archive. Phone auth on iOS needs the APNs key (item 7) and the
reversed client ID URL scheme (already wired through `Secrets.xcconfig`).

## 7. Local development with emulators

```bash
cd functions && npm run build
firebase emulators:start --project demo-ambulink
cd app && flutter run --dart-define=USE_EMULATORS=true   # Android emulator reaches the host via 10.0.2.2
```

Real devices: `--dart-define=EMULATOR_HOST=<your LAN IP>` and start emulators with `--host 0.0.0.0`
(add `"host": "0.0.0.0"` to each emulator in firebase.json). The Auth emulator shows OTP codes in its log/UI.
