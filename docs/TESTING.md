# Testing

| Suite | Command | What it covers |
|---|---|---|
| Functions unit | `cd functions && npm test` | status transitions, fares, geo, dispatch candidate selection, validation (22 tests) |
| Functions integration (emulators) | `cd functions && npm run test:emulator` | full booking flow incl. concurrent accept race, reject → next driver, auth/role/admin checks, no-driver timeout, recovery rate limit; Firestore/Storage security rules (14 tests) |
| Flutter unit + widget | `cd app && flutter analyze && flutter test` | phone normalisation, geohash, polyline decoding, status enum, defensive `Booking.fromMap`, router guard (`decideRedirect`), condition selector, 102 call card in en/ne (17 tests) |
| Admin dashboard e2e | `cd admin && npm run e2e` | real Chromium against emulators: admin login via `set-admin.mjs`, stats, live critical list, driver approval, complaint resolution, admin cancellation, suspension, tariffs, service areas, audit log |

The emulator suites need Java 17+ (Firestore emulator) and use the offline project id `demo-ambulink`,
so they never touch a real project.

## Not covered by automated tests

These need real devices and real credentials, and must be checked manually before launch:

- SMS OTP delivery to Nepali carriers (NTC, Ncell), Google sign-in with your OAuth clients
- Google Maps rendering with your keys, GPS accuracy, background location while a trip is active
- FCM delivery on Android (including battery-optimised devices) and iOS (APNs)
- Navigation hand-off to Google Maps, phone calls, SMS to emergency contacts
- Release builds (R8/ProGuard) on Android and an iOS archive

Suggested manual script: two Android phones (one patient, one approved driver) → critical booking →
driver accepts → each status step → cash collection → rating; then repeat with the driver rejecting,
with no drivers online (expect `no driver available` + 102 advice), and with the patient cancelling.
