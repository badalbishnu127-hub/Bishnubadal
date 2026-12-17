# AMBULINK – architecture

```
 Flutter app (patient / driver)          Admin dashboard (React, Firebase Hosting)
   │  Firebase Auth (phone OTP, Google)     │  Firebase Auth (email/Google) + admin claim
   │  Firestore listeners (read-only*)      │  Firestore listeners + limited admin writes
   │  Callable functions (all mutations)    │  Admin callables
   ▼                                        ▼
 Cloud Functions (asia-south1) ── Firestore ── Cloud Storage
   │   dispatch engine, transactions, FCM, audit log
   └── Cloud Tasks (offer timeouts) + Cloud Scheduler (sweepers)
```

\* Clients write only their own profile fields, emergency contacts, live location and complaints.
Everything that changes a booking goes through a callable function in a Firestore transaction.

## App structure (`app/lib`)

Clean-architecture layering with Riverpod:

- `core/` – theme, enums mirroring server values, utilities (geohash, validators, formatters), shared widgets
- `data/` – models, services (Firebase providers, functions client, location, push, geocoding), repositories
- `features/` – screens and controllers per area: onboarding, auth, patient, driver, common
- `routing/` – go_router with a pure, unit-tested `decideRedirect` (auth → phone-verified → profile → suspended → role). New users start in Patient mode; the Patient/Driver mode switch on both home screens calls `switchMode`, which refuses while a request or trip is in progress and takes a driver offline when leaving Driver mode
- `l10n/` – English and Nepali ARB files (≈280 strings)

## Roles and access

- **Patient / driver**: chosen once after sign-in. A verified phone number (`phone_number` in the ID token)
  is mandatory; Google-only accounts must link a phone by OTP before reaching the app.
- **Driver** can go online only after an admin approves their documents.
- **Admin**: custom claim `admin: true`, granted by `scripts/set-admin.mjs`. Suspension disables the Auth
  account and revokes refresh tokens.

## Data model (Firestore)

| Collection | Doc ID | Contents | Who reads |
|---|---|---|---|
| `users` | uid | phone, name, role (= current mode: `patient` or `driver`; changed only by the `switchMode` function), language, suspended, fcmTokens | self, admin |
| `users/{uid}/emergency_contacts` | auto | name, phone, relation (max 5) | self, admin |
| `patients` | uid | blood group, medical notes, activeBookingId (server) | self, admin |
| `drivers` | uid | profile, licence, document URLs, verificationStatus, rating, trip and cash totals | self, admin |
| `ambulances` | driver uid | registration, type, model, document URLs | self, admin |
| `driver_locations` | driver uid | lat/lng/geohash, online, available, bookingId | self, admin, **patient of the active booking** |
| `bookings` | auto | patient, condition, case type (`medical`/`accident`) + injured count, requester (`self`/`known`/`bystander`) with requester name/phone, pickup/destination, status, history, dispatch state, driver snapshot, fare estimate, payment | patient, assigned driver, drivers currently offered, admin |
| `bookings/{id}/tracking/patient` | fixed | patient live location until pickup | patient, assigned driver, admin |
| `notifications` | auto | in-app inbox | owner, admin |
| `ratings`, `payments` | booking id | trip rating, cash record | server writes, admin |
| `complaints` | auto | user complaints | owner, admin |
| `service_areas`, `config/tariffs` | — | admin-managed reference data | signed-in users |
| `audit_logs`, `admins`, `recovery_requests`, `stats` | — | admin only | admin |

Location privacy: patients never read other drivers' documents. The "nearby ambulances" map uses the
`getNearbyAmbulances` callable, which returns positions rounded to 3 decimal places (about 100 m) with no identities. A
driver sees the patient's exact pickup only once offered the booking, and live patient location only
once assigned. These rules are covered by `functions/test/integration/rules.test.ts`.

## Booking lifecycle

```
searching ──accept──▶ accepted ─▶ on_the_way ─▶ arrived ─▶ picked_up ─▶ reached_hospital ─▶ completed
   │  ▲                  │            │            │
   │  └─ driver_assigned (admin manual assignment; driver still accepts)
   └──────── cancelled (patient before pick-up, admin, or no driver within the search window)
```

Drivers can withdraw before pick-up; the booking returns to `searching` and dispatch continues.

## Dispatch engine (`functions/src/services/dispatch.ts`)

1. `createBooking` (transaction, idempotent via `clientRequestId`, one active booking per patient)
   stores the booking and runs round 1.
2. Each round queries `driver_locations` with geohash ranges around the pickup (`available == true`,
   verified, fresh location, matching ambulance type), skips drivers already notified, sorts by
   distance and offers the booking to a batch via `offeredDriverIds` + high-priority FCM.
3. Priority: by condition; within the same condition, accidents are served just ahead of medical cases (`bookingPriority`).
4. Policy by condition:

   | Condition | Radii (km) | Batch | Offer timeout | Give up after |
   |---|---|---|---|---|
   | critical | 5 → 10 → 20 → 40 | 6 | 25 s | 20 min |
   | medium | 5 → 10 → 20 | 3 | 35 s | 20 min |
   | normal | 5 → 10 → 15 | 2 | 45 s | 25 min |

4. A Cloud Task fires at the offer expiry and runs the next round (rejections trigger the next round
   immediately when every offered driver has declined). A 1-minute sweeper catches missed tasks; a
   5-minute sweeper marks drivers with stale GPS unavailable.
5. `acceptBooking` is a transaction: the first driver wins, others get `already accepted`.
6. When the window ends without acceptance, the booking is cancelled with `no_driver_available` and the
   patient is told to call **102**. The app always shows the 102 call option for critical cases and never
   promises availability or arrival times; ETAs are labelled approximate.

## Payments

Cash only for now: on completion the server creates `payments/{bookingId}` as `pending_collection`;
the driver records the amount collected (`confirmCashPayment`). No payment is ever marked paid by the
client. `functions/src/payments/provider.ts` defines a `PaymentProvider` interface: eSewa/Khalti can be
added by initiating payment server-side and marking it paid only after verifying with the provider's
lookup API (or a signed webhook) from Cloud Functions.

## Notifications

`notifyUsers` writes an inbox document and sends FCM to all of the user's tokens (critical offers on
the `ambulink_emergency` channel with max priority). Push is best-effort; the app also listens to
Firestore in real time, so an offer or status change appears even if a push is lost.
