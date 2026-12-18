#!/usr/bin/env bash
# One-shot GPVC cloud setup + deploy. Run by .github/workflows/deploy.yml.
# Needs: GOOGLE_APPLICATION_CREDENTIALS -> service-account JSON with the
# "Owner" role on the Firebase project (billing must be on for Cloud Run).
# Writes build/firebase.env with the app's --dart-define values.
set -euo pipefail

SA_JSON="${GOOGLE_APPLICATION_CREDENTIALS:?service account json path}"
PROJECT="$(jq -r .project_id "$SA_JSON")"
REGION="${GPVC_REGION:-asia-south1}"
SERVICE="gpvc-api"
FB="npx --yes firebase-tools@13"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/build"

echo "== Project: $PROJECT ($REGION)"
gcloud config set project "$PROJECT" >/dev/null

echo "== Enabling APIs"
gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com \
  firestore.googleapis.com identitytoolkit.googleapis.com fcm.googleapis.com \
  firebase.googleapis.com firebaserules.googleapis.com iam.googleapis.com --quiet

echo "== Firestore database"
if ! gcloud firestore databases describe --database="(default)" >/dev/null 2>&1; then
  gcloud firestore databases create --location="$REGION" --quiet
fi

echo "== Firebase Auth: anonymous (app) + email/password (admins)"
TOKEN="$(gcloud auth print-access-token)"
curl -fsS -X PATCH \
  "https://identitytoolkit.googleapis.com/admin/v2/projects/$PROJECT/config?updateMask=signIn.anonymous.enabled,signIn.email.enabled,signIn.email.passwordRequired" \
  -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -H "X-Goog-User-Project: $PROJECT" \
  -d '{"signIn":{"anonymous":{"enabled":true},"email":{"enabled":true,"passwordRequired":true}}}' >/dev/null \
  || echo "::warning::Could not enable sign-in methods automatically — enable Anonymous and Email/Password in Firebase console > Authentication."

app_id() { # platform display-name
  $FB apps:list "$1" --project "$PROJECT" --json | jq -r --arg n "$2" '.result[]? | select(.displayName==$n) | .appId' | head -1
}

echo "== Firebase apps"
ANDROID_ID="$(app_id ANDROID GPVC-Android)"
[ -n "$ANDROID_ID" ] || ANDROID_ID="$($FB apps:create ANDROID GPVC-Android --package-name np.gpvc.gpvc --project "$PROJECT" --json | jq -r .result.appId)"
IOS_ID="$(app_id IOS GPVC-iOS)"
[ -n "$IOS_ID" ] || IOS_ID="$($FB apps:create IOS GPVC-iOS --bundle-id np.gpvc.gpvc --project "$PROJECT" --json | jq -r .result.appId)"
WEB_ID="$(app_id WEB GPVC-Admin)"
[ -n "$WEB_ID" ] || WEB_ID="$($FB apps:create WEB GPVC-Admin --project "$PROJECT" --json | jq -r .result.appId)"

GS="$($FB apps:sdkconfig ANDROID "$ANDROID_ID" --project "$PROJECT" --json | jq -r .result.fileContents)"
ANDROID_KEY="$(echo "$GS" | jq -r '.client[0].api_key[0].current_key')"
SENDER_ID="$(echo "$GS" | jq -r '.project_info.project_number')"
IOS_PLIST="$($FB apps:sdkconfig IOS "$IOS_ID" --project "$PROJECT" --json | jq -r .result.fileContents)"
IOS_KEY="$(echo "$IOS_PLIST" | python3 -c 'import sys,plistlib;print(plistlib.loads(sys.stdin.buffer.read())["API_KEY"])')"
WEB_JSON="$($FB apps:sdkconfig WEB "$WEB_ID" --project "$PROJECT" --json)"
WEB_CFG="$(echo "$WEB_JSON" | jq -c '.result.sdkConfig // empty')"
if [ -z "$WEB_CFG" ]; then
  WEB_CFG="$(echo "$WEB_JSON" | jq -r .result.fileContents | sed -n '/{/,/}/p' | tr -d '\n' | sed 's/^[^{]*//; s/;$//')"
fi
echo "export default $WEB_CFG;" > "$ROOT/backend/app/static/config.js"

cat > "$ROOT/build/firebase.env" <<EOF
FB_PROJECT_ID=$PROJECT
FB_SENDER_ID=$SENDER_ID
FB_ANDROID_API_KEY=$ANDROID_KEY
FB_ANDROID_APP_ID=$ANDROID_ID
FB_IOS_API_KEY=$IOS_KEY
FB_IOS_APP_ID=$IOS_ID
EOF

echo "== Firestore rules"
(cd "$ROOT" && $FB deploy --only firestore:rules --project "$PROJECT" --non-interactive)

echo "== Cloud Run backend"
gcloud run deploy "$SERVICE" --source "$ROOT/backend" --region "$REGION" --allow-unauthenticated \
  --set-env-vars "GPVC_STORE_BACKEND=firestore,GPVC_ALLOW_DEV_TOKENS=false,GPVC_SMS_PROVIDER=${GPVC_SMS_PROVIDER:-console}" \
  --quiet
URL="$(gcloud run services describe "$SERVICE" --region "$REGION" --format='value(status.url)')"
gcloud run services update "$SERVICE" --region "$REGION" --quiet \
  --update-env-vars "GPVC_PUBLIC_BASE_URL=$URL,GPVC_CORS_ORIGINS=$URL"
if [ -n "${GPVC_SPARROW_TOKEN:-}" ]; then
  gcloud run services update "$SERVICE" --region "$REGION" --quiet \
    --update-env-vars "GPVC_SMS_PROVIDER=sparrow,GPVC_SPARROW_TOKEN=$GPVC_SPARROW_TOKEN"
fi
echo "GPVC_API=$URL" >> "$ROOT/build/firebase.env"

curl -fsS "$URL/healthz" && echo
echo "== Done. Backend: $URL   Admin: $URL/admin/"
