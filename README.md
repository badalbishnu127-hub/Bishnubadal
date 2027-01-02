# Hastatara (हस्ततारा)

Hat, kundali, Nepali patro, mudra dar, sun-chandi ra samachar ko iOS/Android app. Page `src/` ma chha, login/save/live data `src/bridge.js` ra `src/live.js` ma, AI server `functions/` ma.

- `npm ci`, `npm run sync`: app tayar garne
- `npm run check`: NRB, sun-chandi ra samachar ko source chaleko chha ki chhaina herne
- `sh scripts/icons.sh`: logo badlepachhi sabai icon banaune
- `hastatara.config.json`: Firebase web config ra Google client ID. Khali hunda login ra AI band, aru sabai chalchha.

App ID: `com.hastatara.app`
Android test SHA-1: `BF:A0:49:0E:72:5C:7C:AD:4F:3B:D9:55:A7:28:86:D0:8B:CE:8F:FA`

Server deploy: Firebase Blaze plan, `ANTHROPIC_API_KEY` secret, `ADMIN_EMAILS` param, ani `firebase deploy --only functions,firestore:rules`.

Ganana: Astronomy Engine (MIT, Don Cross). Sahar: GeoNames (CC BY 4.0) ra city-timezones (MIT).
