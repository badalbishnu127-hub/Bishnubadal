# AMBULINK build progress

- [x] Firebase config, Firestore schema, indexes, security rules, storage rules
- [x] Cloud Functions: booking, dispatch (priority rounds, timeouts, sweeper), driver trip flow, cash payments, ratings, admin ops, account recovery
- [x] Functions unit tests (22) + emulator integration tests (booking flow + rules, 14)
- [x] Flutter app: auth (phone OTP, Google + mandatory phone link, recovery), patient (booking, critical emergency flow, live tracking, history, emergency contacts, rating), driver (registration + documents, online/offline, offers, trip steps, navigation, cash, history, earnings), notifications, settings, en/ne
- [x] Android/iOS native config (permissions, Maps key placeholders, push, icons, splash, signing)
- [x] Flutter tests (17 unit/widget), `flutter analyze` clean
- [x] Admin dashboard + emulator e2e test
- [x] Docs (setup/credentials, architecture, testing)
- [x] Android APK builds (debug + release, R8) verified in the cloud container — unsigned-for-store (debug key) and without Firebase config until you add yours
- [x] Accident vs medical case type, injured count, and third-party requests (family/friend or a bystander at the scene) — backend, app, admin
- [x] One account, two modes: Patient mode / Driver mode switch (`switchMode`), no role question at sign-up
- [x] Driver registration: licence photo + valid (future) licence expiry, years of driving experience, bluebook photo + bluebook renewal date — all required; expired documents block submission and going online
- [x] Ride sharing (bike taxi + car taxi): Ambulance / Ride choice on the home screen after login; ride booking with pickup, drop, bike/car fares (NPR, admin-overridable `config/tariffs` → `ride_bike`, `ride_car`), seats for car; shared tracking/trip/rating/cash flow; drivers register as Ambulance, Bike or Car and only get requests for their vehicle; ambulance requests always dispatched before rides
- [x] Parcel delivery by bike or car: third home option; parcel size (bike: small/medium, car: any), item, receiver name/phone, who pays (sender/receiver); size surcharge on the ride fare; couriers are the bike/car drivers; statuses read "Parcel picked up / Delivered"
- [ ] Flutter compile check of the accident/third-party, mode-switch and driver-document changes (no Flutter SDK in the cloud container when it was made)
- [ ] iOS build — requires macOS + Xcode
- [ ] Real-device verification with production credentials (see docs/TESTING.md)
