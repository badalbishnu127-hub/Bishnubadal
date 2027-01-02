# Education Guide (EG)

iOS ra Android app. Page `src/index.html` ma chha, phone ko sign-in/save `src/bridge.js` ma, AI server `functions/` ma.

- `npm ci`, `npm run sync`: app tayar garne
- `sh scripts/icons.sh`: logo badlepachhi sabai icon feri banaune
- `eg.config.json`: Firebase web config ra Google client ID. Khali hunda app sign-in bina khulchha.

App ID: `com.educationguide.eg`
Android test SHA-1: `0C:EE:D1:36:81:7D:EB:7B:6B:81:13:59:F0:1F:2D:96:19:BF:AB:64`

Server deploy: Firebase Blaze plan, `ANTHROPIC_API_KEY` secret, ani `firebase deploy --only functions,firestore:rules`.
AI server deploy bhayepachhi `eg.config.json` ma `aiReady` lai `true` garne.
