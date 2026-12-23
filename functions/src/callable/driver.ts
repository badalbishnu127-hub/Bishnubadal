import { HttpsError } from 'firebase-functions/v2/https';
import { geohashForLocation } from 'geofire-common';
import { canDriverTransition, canDriverWithdraw, timestampFieldFor } from '../domain/status';
import { BookingStatus, DRIVING_EXPERIENCE, isStillValid } from '../domain/types';
import * as v from '../domain/validation';
import { audit } from '../lib/audit';
import { AuthedContext, callable, requireCtx } from '../lib/callable';
import { col, db, FieldValue, Timestamp } from '../lib/firebase';
import { byService, messages } from '../lib/messages';
import { notifyUsers } from '../lib/notify';
import { computeRoute } from '../lib/routing';
import { releasePatient, runDispatchRound } from '../services/dispatch';

async function requireDriver(ctx: AuthedContext) {
  const snap = await col.drivers().doc(ctx.uid).get();
  if (!snap.exists) throw new HttpsError('permission-denied', 'Driver profile not found.');
  return snap;
}

function requireApproved(status: unknown) {
  if (status !== 'approved') {
    throw new HttpsError('failed-precondition', 'Your driver account must be verified before you can do this.');
  }
}

/** Driver goes online/offline. Online requires approval; offline is blocked during an active trip. */
export const setDriverAvailability = callable<unknown, unknown>('setDriverAvailability', async (raw, c) => {
  const ctx = requireCtx(c);
  const data = v.asObject(raw, 'request');
  const online = v.bool(data.online, 'online');
  const driver = await requireDriver(ctx);
  const locRef = col.driverLocations().doc(ctx.uid);

  if (online) {
    requireApproved(driver.get('verificationStatus'));
    const pos = v.place({ lat: data.lat, lng: data.lng, address: '' }, 'location');
    const amb = await col.ambulances().doc(ctx.uid).get();
    if (!amb.exists) throw new HttpsError('failed-precondition', 'Register your vehicle first.');
    // Documents must still be valid every time a driver goes online, not only at approval.
    const licence = driver.get('licenseExpiry');
    const bluebook = amb.get('bluebookValidUntil');
    if (licence && !isStillValid(licence)) {
      throw new HttpsError('failed-precondition', 'Your driving licence has expired. Renew it and contact AMBULINK support.');
    }
    if (bluebook && !isStillValid(bluebook)) {
      throw new HttpsError('failed-precondition', 'Your vehicle bluebook has expired. Renew it and contact AMBULINK support.');
    }
    await db.runTransaction(async (tx) => {
      const loc = await tx.get(locRef);
      const bookingId = loc.exists ? loc.get('bookingId') ?? null : null;
      tx.set(
        locRef,
        {
          driverId: ctx.uid,
          online: true,
          available: bookingId == null,
          verified: true,
          bookingId,
          ambulanceType: amb.get('type') ?? null,
          vehicleKind: amb.get('kind') ?? 'ambulance',
          lat: pos.lat,
          lng: pos.lng,
          geohash: geohashForLocation([pos.lat, pos.lng]),
          heading: typeof data.heading === 'number' ? data.heading : null,
          speed: null,
          accuracy: typeof data.accuracy === 'number' ? data.accuracy : null,
          updatedAt: Timestamp.now(),
        },
        { merge: true },
      );
      tx.update(driver.ref, { isOnline: true, lastOnlineAt: Timestamp.now() });
    });
  } else {
    await db.runTransaction(async (tx) => {
      const loc = await tx.get(locRef);
      if (loc.exists && loc.get('bookingId')) {
        throw new HttpsError('failed-precondition', 'Finish or hand over your current trip before going offline.');
      }
      if (loc.exists) tx.update(locRef, { online: false, available: false, updatedAt: Timestamp.now() });
      tx.update(driver.ref, { isOnline: false });
    });
  }
  await audit({ action: 'driver.availability_changed', actorId: ctx.uid, actorRole: 'driver', details: { online } });
  return { online };
});

/** Submits the driver profile + ambulance documents for administrator review. */
export const submitDriverVerification = callable<unknown, unknown>('submitDriverVerification', async (_raw, c) => {
  const ctx = requireCtx(c);
  const driverRef = col.drivers().doc(ctx.uid);
  const ambRef = col.ambulances().doc(ctx.uid);
  await db.runTransaction(async (tx) => {
    const [d, a] = await Promise.all([tx.get(driverRef), tx.get(ambRef)]);
    if (!d.exists) throw new HttpsError('failed-precondition', 'Complete your driver profile first.');
    if (!['unsubmitted', 'rejected'].includes(d.get('verificationStatus'))) {
      throw new HttpsError('failed-precondition', 'Your documents are already submitted.');
    }
    const missing: string[] = [];
    const need = (ok: unknown, label: string) => {
      if (!ok) missing.push(label);
    };
    need(d.get('fullName'), 'full name');
    need(d.get('photoUrl'), 'profile photo');
    need(d.get('licenseNumber'), 'driving licence number');
    need(d.get('licenseExpiry'), 'licence expiry');
    need(d.get('licensePhotoUrl'), 'licence photo');
    need((DRIVING_EXPERIENCE as readonly string[]).includes(d.get('experience')), 'driving experience');
    need(d.get('serviceAreaId'), 'service area');
    need(d.get('emergencyContactName') && d.get('emergencyContactPhone'), 'emergency contact');
    need(a.exists, 'vehicle details');
    if (a.exists) {
      const kind = a.get('kind') ?? 'ambulance';
      need(a.get('registrationNumber'), 'vehicle registration number');
      if (kind === 'ambulance') need(a.get('type'), 'ambulance type');
      else need(a.get('model'), 'vehicle model and colour');
      need(a.get('vehiclePhotoUrl'), 'vehicle photo');
      need(a.get('bluebookUrl'), 'bluebook (vehicle registration certificate)');
      need(a.get('bluebookValidUntil'), 'bluebook renewal date');
      need(a.get('insuranceUrl'), 'insurance document');
    }
    if (missing.length) {
      throw new HttpsError('failed-precondition', `Missing: ${missing.join(', ')}.`, { missing });
    }
    const expired: string[] = [];
    if (!isStillValid(d.get('licenseExpiry'))) expired.push('driving licence');
    if (!isStillValid(a.get('bluebookValidUntil'))) expired.push('bluebook');
    if (expired.length) {
      throw new HttpsError('failed-precondition', `Expired: ${expired.join(', ')}. Renew before submitting.`, { expired });
    }
    tx.update(driverRef, {
      verificationStatus: 'pending',
      submittedAt: Timestamp.now(),
      rejectionReason: null,
    });
    audit({ action: 'driver.submitted_verification', actorId: ctx.uid, actorRole: 'driver', targetId: ctx.uid }, tx);
  });
  return { status: 'pending' };
});

/**
 * Accepts an offered (or admin-assigned) booking. The transaction guarantees
 * that exactly one driver can win a booking, and that a driver can hold only
 * one active booking.
 */
export const acceptBooking = callable<unknown, unknown>('acceptBooking', async (raw, c) => {
  const ctx = requireCtx(c);
  const data = v.asObject(raw, 'request');
  const bookingId = v.id(data.bookingId, 'bookingId');
  const ref = col.bookings().doc(bookingId);
  const driverRef = col.drivers().doc(ctx.uid);
  const locRef = col.driverLocations().doc(ctx.uid);
  const ambRef = col.ambulances().doc(ctx.uid);

  const out = await db.runTransaction(async (tx) => {
    const [b, d, loc, amb] = await Promise.all([tx.get(ref), tx.get(driverRef), tx.get(locRef), tx.get(ambRef)]);
    if (!b.exists) throw new HttpsError('not-found', 'Request not found.');
    if (!d.exists) throw new HttpsError('permission-denied', 'Driver profile not found.');
    requireApproved(d.get('verificationStatus'));

    const status = b.get('status') as BookingStatus;
    const offered: string[] = b.get('offeredDriverIds') ?? [];
    const assignedToMe = status === 'driver_assigned' && b.get('driverId') === ctx.uid;
    if (!(status === 'searching' && offered.includes(ctx.uid)) && !assignedToMe) {
      throw new HttpsError('failed-precondition', 'This request is no longer available.');
    }
    if (!loc.exists || loc.get('online') !== true) {
      throw new HttpsError('failed-precondition', 'Go online before accepting requests.');
    }
    const currentBooking = loc.get('bookingId');
    if (currentBooking && currentBooking !== bookingId) {
      throw new HttpsError('failed-precondition', 'You already have an active trip.');
    }
    const service = b.get('service') ?? 'ambulance';
    const kind = amb.get('kind') ?? 'ambulance';
    if ((service !== 'ambulance' && kind !== b.get('rideVehicle')) || (service === 'ambulance' && kind !== 'ambulance')) {
      throw new HttpsError('failed-precondition', 'This request is for a different vehicle.');
    }

    const now = Timestamp.now();
    tx.update(ref, {
      status: 'accepted',
      driverId: ctx.uid,
      driver: {
        id: ctx.uid,
        name: d.get('fullName') ?? '',
        phone: d.get('phone') ?? ctx.phone,
        photoUrl: d.get('photoUrl') ?? null,
        rating: d.get('rating') ?? null,
        ambulanceRegistration: amb.get('registrationNumber') ?? '',
        ambulanceType: amb.get('type') ?? null,
        ambulanceModel: amb.get('model') ?? null,
        vehicleKind: kind,
      },
      offeredDriverIds: [],
      offerExpiresAt: null,
      acceptedAt: now,
      updatedAt: now,
      statusHistory: FieldValue.arrayUnion({ status: 'accepted', at: now, by: ctx.uid }),
    });
    tx.update(locRef, { available: false, bookingId });
    audit({ action: 'booking.accepted', actorId: ctx.uid, actorRole: 'driver', bookingId }, tx);
    return {
      patientId: b.get('patientId') as string,
      others: offered.filter((id) => id !== ctx.uid),
      pickup: b.get('pickup') as { lat: number; lng: number },
      driverPos: { lat: loc.get('lat') as number, lng: loc.get('lng') as number },
      driverName: (d.get('fullName') ?? 'Your driver') as string,
      service: service as string,
    };
  });

  const route = await computeRoute(out.driverPos, out.pickup);
  await Promise.all([
    ref.update({
      driverEta: {
        minutes: route.durationMinutes,
        distanceKm: route.distanceKm,
        approximate: route.approximate,
        computedAt: Timestamp.now(),
      },
    }),
    notifyUsers([out.patientId], {
      type: 'booking_update',
      bookingId,
      priority: 'high',
      ...byService(
        out.service,
        () => messages.driverAccepted(out.driverName, route.durationMinutes),
        () => messages.rideAccepted(out.driverName, route.durationMinutes),
        () => messages.deliveryAccepted(out.driverName, route.durationMinutes),
      ),
    }),
    notifyUsers(out.others, { type: 'booking_taken', bookingId, inbox: false, priority: 'normal', ...messages.requestTaken() }),
  ]);
  return { ok: true, eta: route };
});

/** Driver declines an offer. If nobody else holds the offer, dispatch moves on immediately. */
export const rejectBooking = callable<unknown, unknown>('rejectBooking', async (raw, c) => {
  const ctx = requireCtx(c);
  const data = v.asObject(raw, 'request');
  const bookingId = v.id(data.bookingId, 'bookingId');
  const ref = col.bookings().doc(bookingId);

  const out = await db.runTransaction(async (tx) => {
    const b = await tx.get(ref);
    if (!b.exists) throw new HttpsError('not-found', 'Request not found.');
    const status = b.get('status');
    const offered: string[] = b.get('offeredDriverIds') ?? [];
    const assignedToMe = status === 'driver_assigned' && b.get('driverId') === ctx.uid;
    if (!assignedToMe && !(status === 'searching' && offered.includes(ctx.uid))) {
      return { redispatch: false, round: 0 };
    }
    const remaining = offered.filter((id) => id !== ctx.uid);
    const now = Timestamp.now();
    tx.update(ref, {
      ...(assignedToMe ? { status: 'searching', driverId: null, driver: null } : {}),
      offeredDriverIds: remaining,
      rejectedDriverIds: FieldValue.arrayUnion(ctx.uid),
      updatedAt: now,
      ...(assignedToMe ? { statusHistory: FieldValue.arrayUnion({ status: 'searching', at: now, by: ctx.uid }) } : {}),
    });
    audit({ action: 'booking.rejected', actorId: ctx.uid, actorRole: 'driver', bookingId }, tx);
    return { redispatch: remaining.length === 0, round: b.get('dispatchRound') as number };
  });

  if (out.redispatch) await runDispatchRound(bookingId, { expectedRound: out.round });
  return { ok: true };
});

/** Advances the trip one step (on the way → arrived → picked up → reached hospital → completed). */
export const updateTripStatus = callable<unknown, unknown>('updateTripStatus', async (raw, c) => {
  const ctx = requireCtx(c);
  const data = v.asObject(raw, 'request');
  const bookingId = v.id(data.bookingId, 'bookingId');
  const next = v.bookingStatus(data.status);
  const ref = col.bookings().doc(bookingId);
  const locRef = col.driverLocations().doc(ctx.uid);

  const out = await db.runTransaction(async (tx) => {
    const [b, loc] = await Promise.all([tx.get(ref), tx.get(locRef)]);
    if (!b.exists || b.get('driverId') !== ctx.uid) throw new HttpsError('not-found', 'Trip not found.');
    const current = b.get('status') as BookingStatus;
    const service = (b.get('service') ?? 'ambulance') as string;
    if (current === next) return { patientId: b.get('patientId') as string, changed: false, service };
    if (service !== 'ambulance' && next === 'reached_hospital') {
      throw new HttpsError('failed-precondition', 'Rides and deliveries go straight from pickup to completed.');
    }
    if (!canDriverTransition(current, next)) {
      throw new HttpsError('failed-precondition', `Cannot change trip from ${current} to ${next}.`);
    }
    const patientId = b.get('patientId') as string;
    const now = Timestamp.now();
    if (next === 'completed') {
      await releasePatient(tx, patientId, bookingId);
      const fare = b.get('fareEstimate');
      tx.set(col.payments().doc(bookingId), {
        bookingId,
        patientId,
        driverId: ctx.uid,
        method: 'cash',
        provider: 'cash',
        currency: 'NPR',
        estimatedAmount: fare?.amount ?? null,
        amount: null,
        status: 'pending_collection',
        createdAt: now,
        updatedAt: now,
      });
      if (loc.exists) tx.update(locRef, { bookingId: null, available: loc.get('online') === true });
      tx.update(col.drivers().doc(ctx.uid), { completedTrips: FieldValue.increment(1) });
    }
    tx.update(ref, {
      status: next,
      [timestampFieldFor(next)]: now,
      updatedAt: now,
      statusHistory: FieldValue.arrayUnion({ status: next, at: now, by: ctx.uid }),
    });
    audit(
      { action: 'booking.status_changed', actorId: ctx.uid, actorRole: 'driver', bookingId, details: { from: current, to: next } },
      tx,
    );
    return { patientId, changed: true, service };
  });

  if (out.changed) {
    await notifyUsers([out.patientId], {
      type: 'booking_update',
      bookingId,
      priority: 'high',
      ...byService(out.service, () => messages.status(next), () => messages.rideStatus(next), () => messages.deliveryStatus(next)),
    });
  }
  return { ok: true, status: next };
});

/** Driver cannot continue before pickup (breakdown etc.): booking goes back to searching. */
export const withdrawFromBooking = callable<unknown, unknown>('withdrawFromBooking', async (raw, c) => {
  const ctx = requireCtx(c);
  const data = v.asObject(raw, 'request');
  const bookingId = v.id(data.bookingId, 'bookingId');
  const reason = v.str(data.reason, 'reason', { max: 300, optional: true }) ?? '';
  const ref = col.bookings().doc(bookingId);
  const locRef = col.driverLocations().doc(ctx.uid);

  const out = await db.runTransaction(async (tx) => {
    const [b, loc] = await Promise.all([tx.get(ref), tx.get(locRef)]);
    if (!b.exists || b.get('driverId') !== ctx.uid) throw new HttpsError('not-found', 'Trip not found.');
    if (!canDriverWithdraw(b.get('status'))) {
      throw new HttpsError('failed-precondition', 'You cannot withdraw after the patient has been picked up.');
    }
    const now = Timestamp.now();
    tx.update(ref, {
      status: 'searching',
      driverId: null,
      driver: null,
      driverEta: null,
      rejectedDriverIds: FieldValue.arrayUnion(ctx.uid),
      offeredDriverIds: [],
      // Let previously notified drivers receive the request again.
      notifiedDriverIds: [],
      updatedAt: now,
      statusHistory: FieldValue.arrayUnion({ status: 'searching', at: now, by: ctx.uid, note: 'driver_withdrew' }),
    });
    if (loc.exists) tx.update(locRef, { bookingId: null, available: loc.get('online') === true });
    audit({ action: 'booking.driver_withdrew', actorId: ctx.uid, actorRole: 'driver', bookingId, details: { reason } }, tx);
    return {
      patientId: b.get('patientId') as string,
      round: b.get('dispatchRound') as number,
      service: (b.get('service') ?? 'ambulance') as string,
    };
  });

  await notifyUsers([out.patientId], {
    type: 'booking_update',
    bookingId,
    priority: 'high',
    ...byService(out.service, messages.driverWithdrew, messages.riderWithdrew, messages.courierWithdrew),
  });
  await runDispatchRound(bookingId, { expectedRound: out.round });
  return { ok: true };
});

/** Driver records the cash amount actually received from the patient. */
export const confirmCashPayment = callable<unknown, unknown>('confirmCashPayment', async (raw, c) => {
  const ctx = requireCtx(c);
  const data = v.asObject(raw, 'request');
  const bookingId = v.id(data.bookingId, 'bookingId');
  const amount = v.money(data.amount, 'amount');
  const payRef = col.payments().doc(bookingId);
  const bookingRef = col.bookings().doc(bookingId);
  await db.runTransaction(async (tx) => {
    const [p, b] = await Promise.all([tx.get(payRef), tx.get(bookingRef)]);
    if (!p.exists || p.get('driverId') !== ctx.uid) throw new HttpsError('not-found', 'Payment record not found.');
    if (p.get('status') === 'collected') throw new HttpsError('already-exists', 'Payment already recorded.');
    const now = Timestamp.now();
    tx.update(payRef, { amount, status: 'collected', collectedAt: now, updatedAt: now });
    if (b.exists) tx.update(bookingRef, { payment: { method: 'cash', status: 'collected', amount, currency: 'NPR' }, updatedAt: now });
    tx.set(
      col.drivers().doc(ctx.uid),
      { totalCashCollected: FieldValue.increment(amount) },
      { merge: true },
    );
    audit({ action: 'payment.cash_collected', actorId: ctx.uid, actorRole: 'driver', bookingId, details: { amount } }, tx);
  });
  return { ok: true };
});
