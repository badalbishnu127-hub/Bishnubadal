import { HttpsError } from 'firebase-functions/v2/https';
import { estimateDeliveryFare, estimateFare, estimateRideFare } from '../domain/fare';
import { coarsen, haversineKm, approxEtaMinutes, approxRoadKm } from '../domain/geo';
import { canPatientCancel, isActive } from '../domain/status';
import { BIKE_PACKAGE_SIZES, bookingPriority, DELIVERY_PRIORITY, RIDE_PRIORITY, RIDE_SEATS, RIDE_VEHICLES } from '../domain/types';
import * as v from '../domain/validation';
import { audit } from '../lib/audit';
import { callable, requireCtx } from '../lib/callable';
import { col, db, FieldValue, Timestamp } from '../lib/firebase';
import { messages } from '../lib/messages';
import { notifyUsers } from '../lib/notify';
import { computeRoute } from '../lib/routing';
import { loadRideTariffs, loadTariffs } from '../lib/tariffs';
import { findCandidates, releasePatient, runDispatchRound } from '../services/dispatch';
import { geohashForLocation } from 'geofire-common';
import { vehicleMatches } from '../domain/dispatch';

/** Shows how many ambulances are nearby, with coarse positions and no identities. */
export const getNearbyAmbulances = callable<unknown, unknown>('getNearbyAmbulances', async (raw) => {
  const data = v.asObject(raw, 'request');
  const center = v.place({ ...data, address: '' }, 'location');
  const radiusKm = Math.min(20, Math.max(1, typeof data.radiusKm === 'number' ? data.radiusKm : 10));
  const type = v.ambulanceType(data.ambulanceType);
  const now = Date.now();
  const candidates = (await findCandidates(center, radiusKm)).filter(
    (c) =>
      c.online &&
      c.available &&
      c.verified &&
      c.distanceKm <= radiusKm &&
      now - c.updatedAtMs < 180_000 &&
      vehicleMatches(c, 'ambulance', null, type, 'normal'),
  );
  candidates.sort((a, b) => a.distanceKm - b.distanceKm);
  // Positions are re-fetched by the driver's own location doc; only coarse data is shared here.
  const docs = await db.getAll(...candidates.slice(0, 25).map((c) => col.driverLocations().doc(c.driverId)));
  const ambulances = docs.map((d, i) => {
    const c = candidates[i];
    const p = coarsen({ lat: d.get('lat'), lng: d.get('lng') });
    const road = c.distanceKm * 1.35;
    return {
      ref: `a${i + 1}`,
      type: c.ambulanceType,
      lat: p.lat,
      lng: p.lng,
      distanceKm: Math.round(c.distanceKm * 10) / 10,
      etaMinutes: approxEtaMinutes(road),
    };
  });
  return { ambulances, approximate: true };
});

/** Fare + distance estimate shown before booking. */
export const getFareEstimate = callable<unknown, unknown>('getFareEstimate', async (raw) => {
  const data = v.asObject(raw, 'request');
  const pickup = v.place(data.pickup, 'pickup');
  const destination = v.place(data.destination, 'destination');
  const type = v.ambulanceType(data.ambulanceType);
  const [route, tariffs] = await Promise.all([computeRoute(pickup, destination), loadTariffs()]);
  return {
    fare: estimateFare(route.distanceKm, type, tariffs, route.approximate),
    route,
  };
});

/** Route between two points (server-side key). Used for drawing the trip path. */
export const getRoute = callable<unknown, unknown>('getRoute', async (raw) => {
  const data = v.asObject(raw, 'request');
  const origin = v.place({ ...v.asObject(data.origin, 'origin'), address: '' }, 'origin');
  const destination = v.place({ ...v.asObject(data.destination, 'destination'), address: '' }, 'destination');
  if (haversineKm(origin, destination) > 500) throw new HttpsError('invalid-argument', 'Route too long.');
  return computeRoute(origin, destination);
});

/**
 * Creates a booking and starts dispatch. Prevents duplicate active bookings
 * per patient with a transaction on `patients/{uid}.activeBookingId`.
 */
export const createBooking = callable<unknown, unknown>('createBooking', async (raw, c) => {
  const ctx = requireCtx(c);
  const data = v.asObject(raw, 'request');
  const condition = v.condition(data.condition);
  const caseType = v.caseType(data.caseType);
  const requesterRelation = v.requesterRelation(data.requesterRelation);
  const injuredCount = caseType === 'accident' ? v.injuredCount(data.injuredCount) : 1;
  const pickup = v.place(data.pickup, 'pickup');
  const destination = v.optionalPlace(data.destination, 'destination');
  if (!destination && condition !== 'critical') {
    throw new HttpsError('invalid-argument', 'Please choose a destination.');
  }
  const ambulanceType = v.ambulanceType(data.ambulanceType);
  const notes = v.str(data.notes, 'notes', { max: 300, optional: true }) ?? '';
  const patientName = v.str(data.patientName, 'patientName', { max: 80, optional: true });
  const contactPhone = data.contactPhone ? v.e164(data.contactPhone, 'contactPhone') : ctx.phone;
  const requestId = data.clientRequestId ? v.id(data.clientRequestId, 'clientRequestId') : null;

  const userSnap = await col.users().doc(ctx.uid).get();
  if (!userSnap.exists || userSnap.get('role') !== 'patient') {
    throw new HttpsError('permission-denied', 'Only patient accounts can request an ambulance.');
  }

  const tariffs = await loadTariffs();
  const tripKm = destination ? approxRoadKm(pickup, destination) : 0;
  const fare = destination ? estimateFare(tripKm, ambulanceType, tariffs, true) : null;

  const patientRef = col.patients().doc(ctx.uid);
  // Idempotency: the same clientRequestId (e.g. a retried request after a network
  // drop) maps to the same booking document.
  const bookingRef = requestId ? col.bookings().doc(`${ctx.uid.slice(0, 12)}_${requestId}`) : col.bookings().doc();

  const result = await db.runTransaction(async (tx) => {
    const [patientSnap, existing] = await Promise.all([tx.get(patientRef), tx.get(bookingRef)]);
    if (existing.exists) return { bookingId: bookingRef.id, duplicate: true };

    const activeId: string | null = patientSnap.exists ? patientSnap.get('activeBookingId') ?? null : null;
    if (activeId) {
      const active = await tx.get(col.bookings().doc(activeId));
      if (active.exists && isActive(active.get('status'))) {
        throw new HttpsError('already-exists', 'You already have an active ambulance request.', { bookingId: activeId });
      }
    }

    const now = Timestamp.now();
    tx.set(bookingRef, {
      id: bookingRef.id,
      service: 'ambulance',
      patientId: ctx.uid,
      // For a bystander request the patient is usually a stranger whose name is unknown.
      patientName:
        patientName ??
        (requesterRelation === 'self' ? userSnap.get('displayName') ?? 'Patient' : requesterRelation === 'bystander' ? 'Unknown' : 'Patient'),
      patientPhone: contactPhone,
      // The person who asked for the ambulance (may differ from the patient).
      requesterRelation,
      requesterName: userSnap.get('displayName') ?? null,
      requesterPhone: ctx.phone,
      caseType,
      injuredCount,
      condition,
      priority: bookingPriority(condition, caseType),
      ambulanceType,
      notes,
      pickup: { ...pickup, geohash: geohashForLocation([pickup.lat, pickup.lng]) },
      destination,
      status: 'searching',
      statusHistory: [{ status: 'searching', at: now, by: ctx.uid }],
      driverId: null,
      driver: null,
      offeredDriverIds: [],
      notifiedDriverIds: [],
      rejectedDriverIds: [],
      dispatchRound: 0,
      offerExpiresAt: null,
      searchRadiusKm: null,
      fareEstimate: fare,
      tripDistanceKm: destination ? Math.round(tripKm * 10) / 10 : null,
      payment: { method: 'cash', status: 'unpaid', amount: null, currency: 'NPR' },
      driverEta: null,
      rated: false,
      createdAt: now,
      updatedAt: now,
    });
    tx.set(
      patientRef,
      { activeBookingId: bookingRef.id, totalBookings: FieldValue.increment(1), updatedAt: now },
      { merge: true },
    );
    audit(
      {
        action: condition === 'critical' ? 'booking.critical_created' : 'booking.created',
        actorId: ctx.uid,
        actorRole: 'patient',
        bookingId: bookingRef.id,
        details: { condition, caseType, requesterRelation, injuredCount, ambulanceType },
      },
      tx,
    );
    return { bookingId: bookingRef.id, duplicate: false };
  });

  if (!result.duplicate) {
    await runDispatchRound(result.bookingId);
  }
  return result;
});

/** Patient cancels a booking before pickup. Frees the assigned driver. */
export const cancelBooking = callable<unknown, unknown>('cancelBooking', async (raw, c) => {
  const ctx = requireCtx(c);
  const data = v.asObject(raw, 'request');
  const bookingId = v.id(data.bookingId, 'bookingId');
  const reason = v.cancelReason(data.reason);
  const ref = col.bookings().doc(bookingId);

  const out = await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists || snap.get('patientId') !== ctx.uid) throw new HttpsError('not-found', 'Booking not found.');
    const status = snap.get('status');
    if (!canPatientCancel(status)) {
      throw new HttpsError('failed-precondition', 'This booking can no longer be cancelled.');
    }
    const driverId: string | null = snap.get('driverId');
    const offered: string[] = snap.get('offeredDriverIds') ?? [];
    let driverLocSnap = null;
    if (driverId) driverLocSnap = await tx.get(col.driverLocations().doc(driverId));
    await releasePatient(tx, ctx.uid, bookingId);

    const now = Timestamp.now();
    tx.update(ref, {
      status: 'cancelled',
      cancelReason: reason,
      cancelledBy: 'patient',
      cancelledAt: now,
      offeredDriverIds: [],
      offerExpiresAt: null,
      updatedAt: now,
      statusHistory: FieldValue.arrayUnion({ status: 'cancelled', at: now, by: ctx.uid }),
    });
    if (driverId && driverLocSnap?.exists && driverLocSnap.get('bookingId') === bookingId) {
      tx.update(driverLocSnap.ref, {
        bookingId: null,
        available: driverLocSnap.get('online') === true,
      });
    }
    audit({ action: 'booking.cancelled', actorId: ctx.uid, actorRole: 'patient', bookingId, details: { reason, status } }, tx);
    return { driverId, offered };
  });

  await Promise.all([
    out.driverId
      ? notifyUsers([out.driverId], { type: 'booking_cancelled', bookingId, priority: 'high', ...messages.cancelledByPatient() })
      : Promise.resolve(),
    notifyUsers(out.offered.filter((d) => d !== out.driverId), {
      type: 'booking_taken',
      bookingId,
      inbox: false,
      priority: 'normal',
      ...messages.requestTaken(),
    }),
  ]);
  return { ok: true };
});

/** Patient rates a completed trip (once). Updates the driver's running average. */
export const rateTrip = callable<unknown, unknown>('rateTrip', async (raw, c) => {
  const ctx = requireCtx(c);
  const data = v.asObject(raw, 'request');
  const bookingId = v.id(data.bookingId, 'bookingId');
  const stars = v.rating(data.rating);
  const comment = v.str(data.comment, 'comment', { max: 500, optional: true }) ?? '';
  const ref = col.bookings().doc(bookingId);

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists || snap.get('patientId') !== ctx.uid) throw new HttpsError('not-found', 'Booking not found.');
    if (snap.get('status') !== 'completed') throw new HttpsError('failed-precondition', 'Only completed trips can be rated.');
    if (snap.get('rated') === true) throw new HttpsError('already-exists', 'You have already rated this trip.');
    const driverId: string = snap.get('driverId');
    const driverRef = col.drivers().doc(driverId);
    const driverSnap = await tx.get(driverRef);
    const count = (driverSnap.get('ratingCount') ?? 0) as number;
    const avg = (driverSnap.get('rating') ?? 0) as number;
    const newCount = count + 1;
    const newAvg = Math.round(((avg * count + stars) / newCount) * 100) / 100;
    const now = Timestamp.now();
    tx.set(col.ratings().doc(bookingId), {
      bookingId,
      patientId: ctx.uid,
      driverId,
      rating: stars,
      comment,
      createdAt: now,
    });
    tx.update(ref, { rated: true, updatedAt: now });
    tx.update(driverRef, { rating: newAvg, ratingCount: newCount });
  });
  return { ok: true };
});

/** Ride sharing: how many bikes and cars are near the passenger right now (no identities). */
export const getNearbyRides = callable<unknown, unknown>('getNearbyRides', async (raw) => {
  const data = v.asObject(raw, 'request');
  const center = v.place({ ...data, address: '' }, 'location');
  const now = Date.now();
  const pool = (await findCandidates(center, 5)).filter(
    (c) => c.online && c.available && c.verified && c.distanceKm <= 5 && now - c.updatedAtMs < 180_000,
  );
  const out: Record<string, { count: number; nearestKm: number | null; etaMinutes: number | null }> = {};
  for (const vehicle of RIDE_VEHICLES) {
    const list = pool.filter((c) => c.vehicleKind === vehicle).sort((a, b) => a.distanceKm - b.distanceKm);
    const nearest = list[0]?.distanceKm ?? null;
    out[vehicle] = {
      count: list.length,
      nearestKm: nearest == null ? null : Math.round(nearest * 10) / 10,
      etaMinutes: nearest == null ? null : approxEtaMinutes(nearest * 1.35),
    };
  }
  return { vehicles: out, approximate: true };
});

/** Ride sharing: fares for bike and car between pickup and drop. */
export const getRideEstimate = callable<unknown, unknown>('getRideEstimate', async (raw) => {
  const data = v.asObject(raw, 'request');
  const pickup = v.place(data.pickup, 'pickup');
  const destination = v.place(data.destination, 'destination');
  if (haversineKm(pickup, destination) > 150) throw new HttpsError('invalid-argument', 'Ride too long.');
  const [route, tariffs] = await Promise.all([computeRoute(pickup, destination), loadRideTariffs()]);
  return {
    route,
    fares: Object.fromEntries(RIDE_VEHICLES.map((veh) => [veh, estimateRideFare(route.distanceKm, veh, tariffs, route.approximate)])),
  };
});

/**
 * Ride sharing: books a bike or car taxi and starts dispatch. Shares the
 * one-active-trip-per-person lock with ambulance requests, so nobody can hold
 * a ride while an ambulance request is open (or the other way round).
 */
export const createRide = callable<unknown, unknown>('createRide', async (raw, c) => {
  const ctx = requireCtx(c);
  const data = v.asObject(raw, 'request');
  const vehicle = v.rideVehicle(data.vehicle);
  const pickup = v.place(data.pickup, 'pickup');
  const destination = v.place(data.destination, 'destination');
  if (haversineKm(pickup, destination) < 0.2) throw new HttpsError('invalid-argument', 'Pickup and drop are too close.');
  if (haversineKm(pickup, destination) > 150) throw new HttpsError('invalid-argument', 'Ride too long.');
  const seats = typeof data.seats === 'number' && Number.isInteger(data.seats) ? data.seats : 1;
  if (seats < 1 || seats > RIDE_SEATS[vehicle]) {
    throw new HttpsError('invalid-argument', `A ${vehicle} takes 1 to ${RIDE_SEATS[vehicle]} passengers.`);
  }
  const notes = v.str(data.notes, 'notes', { max: 200, optional: true }) ?? '';
  const requestId = data.clientRequestId ? v.id(data.clientRequestId, 'clientRequestId') : null;
  // A ride booked for someone else: the passenger's name and phone go to the rider.
  const passengerPhone = data.passengerPhone ? v.e164(data.passengerPhone, 'passengerPhone') : null;
  const passengerName = passengerPhone ? v.requiredStr(data.passengerName, 'passengerName', 80, 2) : null;

  const userSnap = await col.users().doc(ctx.uid).get();
  if (!userSnap.exists || userSnap.get('role') !== 'patient') {
    throw new HttpsError('permission-denied', 'Switch to customer mode to book a ride.');
  }
  const tariffs = await loadRideTariffs();
  const tripKm = approxRoadKm(pickup, destination);
  const fare = estimateRideFare(tripKm, vehicle, tariffs, true);

  const patientRef = col.patients().doc(ctx.uid);
  const bookingRef = requestId ? col.bookings().doc(`${ctx.uid.slice(0, 12)}_${requestId}`) : col.bookings().doc();

  const result = await db.runTransaction(async (tx) => {
    const [patientSnap, existing] = await Promise.all([tx.get(patientRef), tx.get(bookingRef)]);
    if (existing.exists) return { bookingId: bookingRef.id, duplicate: true };
    const activeId: string | null = patientSnap.exists ? patientSnap.get('activeBookingId') ?? null : null;
    if (activeId) {
      const active = await tx.get(col.bookings().doc(activeId));
      if (active.exists && isActive(active.get('status'))) {
        throw new HttpsError('already-exists', 'You already have an active trip.', { bookingId: activeId });
      }
    }
    const now = Timestamp.now();
    tx.set(bookingRef, {
      id: bookingRef.id,
      service: 'ride',
      rideVehicle: vehicle,
      seats,
      patientId: ctx.uid,
      patientName: passengerName ?? userSnap.get('displayName') ?? 'Passenger',
      patientPhone: passengerPhone ?? ctx.phone,
      requesterRelation: passengerPhone ? 'known' : 'self',
      requesterName: userSnap.get('displayName') ?? null,
      requesterPhone: ctx.phone,
      caseType: null,
      injuredCount: null,
      // Rides reuse the booking pipeline; condition only selects defaults and is never shown.
      condition: 'normal',
      priority: RIDE_PRIORITY,
      ambulanceType: 'any',
      notes,
      pickup: { ...pickup, geohash: geohashForLocation([pickup.lat, pickup.lng]) },
      destination,
      status: 'searching',
      statusHistory: [{ status: 'searching', at: now, by: ctx.uid }],
      driverId: null,
      driver: null,
      offeredDriverIds: [],
      notifiedDriverIds: [],
      rejectedDriverIds: [],
      dispatchRound: 0,
      offerExpiresAt: null,
      searchRadiusKm: null,
      fareEstimate: fare,
      tripDistanceKm: Math.round(tripKm * 10) / 10,
      payment: { method: 'cash', status: 'unpaid', amount: null, currency: 'NPR' },
      driverEta: null,
      rated: false,
      createdAt: now,
      updatedAt: now,
    });
    tx.set(patientRef, { activeBookingId: bookingRef.id, totalRides: FieldValue.increment(1), updatedAt: now }, { merge: true });
    audit({ action: 'ride.created', actorId: ctx.uid, actorRole: 'patient', bookingId: bookingRef.id, details: { vehicle, seats } }, tx);
    return { bookingId: bookingRef.id, duplicate: false };
  });
  if (!result.duplicate) await runDispatchRound(result.bookingId);
  return { ...result, fare };
});

/** Delivery: fares for bike and car for a parcel size (a bike takes small and medium parcels). */
export const getDeliveryEstimate = callable<unknown, unknown>('getDeliveryEstimate', async (raw) => {
  const data = v.asObject(raw, 'request');
  const pickup = v.place(data.pickup, 'pickup');
  const destination = v.place(data.destination, 'destination');
  const size = v.packageSize(data.packageSize);
  if (haversineKm(pickup, destination) > 150) throw new HttpsError('invalid-argument', 'Delivery too far.');
  const [route, tariffs] = await Promise.all([computeRoute(pickup, destination), loadRideTariffs()]);
  const fares: Record<string, unknown> = {};
  for (const veh of RIDE_VEHICLES) {
    if (veh === 'bike' && !BIKE_PACKAGE_SIZES.includes(size)) continue;
    fares[veh] = estimateDeliveryFare(route.distanceKm, veh, size, tariffs, route.approximate);
  }
  return { route, fares };
});

/**
 * Parcel delivery by bike or car. The sender books it; the receiver's name and
 * phone go to the courier. Shares the one-active-trip lock with rides and
 * ambulance requests.
 */
export const createDelivery = callable<unknown, unknown>('createDelivery', async (raw, c) => {
  const ctx = requireCtx(c);
  const data = v.asObject(raw, 'request');
  const vehicle = v.rideVehicle(data.vehicle);
  const size = v.packageSize(data.packageSize);
  if (vehicle === 'bike' && !BIKE_PACKAGE_SIZES.includes(size)) {
    throw new HttpsError('invalid-argument', 'A large parcel needs a car.');
  }
  const pickup = v.place(data.pickup, 'pickup');
  const destination = v.place(data.destination, 'destination');
  if (haversineKm(pickup, destination) < 0.1) throw new HttpsError('invalid-argument', 'Pickup and drop are too close.');
  if (haversineKm(pickup, destination) > 150) throw new HttpsError('invalid-argument', 'Delivery too far.');
  const itemDescription = v.requiredStr(data.itemDescription, 'itemDescription', 120, 2);
  const receiverName = v.requiredStr(data.receiverName, 'receiverName', 80, 2);
  const receiverPhone = v.e164(data.receiverPhone, 'receiverPhone');
  const payer = v.deliveryPayer(data.payer);
  // Person who hands over the parcel at pickup (defaults to the account holder).
  const senderPhone = data.senderPhone ? v.e164(data.senderPhone, 'senderPhone') : ctx.phone;
  const senderNameIn = v.str(data.senderName, 'senderName', { max: 80, optional: true });
  // Declared value of the goods in NPR (for the courier's care and any claim).
  const itemValue = data.itemValue === undefined || data.itemValue === null ? null : v.money(data.itemValue, 'itemValue');
  if (itemValue !== null && itemValue > 1_000_000) throw new HttpsError('invalid-argument', 'Item value is too high for delivery.');
  const notes = v.str(data.notes, 'notes', { max: 200, optional: true }) ?? '';
  const requestId = data.clientRequestId ? v.id(data.clientRequestId, 'clientRequestId') : null;

  const userSnap = await col.users().doc(ctx.uid).get();
  if (!userSnap.exists || userSnap.get('role') !== 'patient') {
    throw new HttpsError('permission-denied', 'Switch to customer mode to send a parcel.');
  }
  const tariffs = await loadRideTariffs();
  const tripKm = approxRoadKm(pickup, destination);
  const fare = estimateDeliveryFare(tripKm, vehicle, size, tariffs, true);

  const patientRef = col.patients().doc(ctx.uid);
  const bookingRef = requestId ? col.bookings().doc(`${ctx.uid.slice(0, 12)}_${requestId}`) : col.bookings().doc();

  const result = await db.runTransaction(async (tx) => {
    const [patientSnap, existing] = await Promise.all([tx.get(patientRef), tx.get(bookingRef)]);
    if (existing.exists) return { bookingId: bookingRef.id, duplicate: true };
    const activeId: string | null = patientSnap.exists ? patientSnap.get('activeBookingId') ?? null : null;
    if (activeId) {
      const active = await tx.get(col.bookings().doc(activeId));
      if (active.exists && isActive(active.get('status'))) {
        throw new HttpsError('already-exists', 'You already have an active trip.', { bookingId: activeId });
      }
    }
    const now = Timestamp.now();
    tx.set(bookingRef, {
      id: bookingRef.id,
      service: 'delivery',
      rideVehicle: vehicle,
      packageSize: size,
      itemDescription,
      receiverName,
      receiverPhone,
      payer,
      itemValue,
      senderName: senderNameIn ?? userSnap.get('displayName') ?? 'Sender',
      senderPhone,
      seats: 0,
      patientId: ctx.uid,
      // The sender is the contact at pickup.
      patientName: senderNameIn ?? userSnap.get('displayName') ?? 'Sender',
      patientPhone: senderPhone,
      requesterRelation: senderPhone === ctx.phone ? 'self' : 'known',
      requesterName: userSnap.get('displayName') ?? null,
      requesterPhone: ctx.phone,
      caseType: null,
      injuredCount: null,
      condition: 'normal',
      priority: DELIVERY_PRIORITY,
      ambulanceType: 'any',
      notes,
      pickup: { ...pickup, geohash: geohashForLocation([pickup.lat, pickup.lng]) },
      destination,
      status: 'searching',
      statusHistory: [{ status: 'searching', at: now, by: ctx.uid }],
      driverId: null,
      driver: null,
      offeredDriverIds: [],
      notifiedDriverIds: [],
      rejectedDriverIds: [],
      dispatchRound: 0,
      offerExpiresAt: null,
      searchRadiusKm: null,
      fareEstimate: fare,
      tripDistanceKm: Math.round(tripKm * 10) / 10,
      payment: { method: 'cash', status: 'unpaid', amount: null, currency: 'NPR', payer },
      driverEta: null,
      rated: false,
      createdAt: now,
      updatedAt: now,
    });
    tx.set(patientRef, { activeBookingId: bookingRef.id, totalDeliveries: FieldValue.increment(1), updatedAt: now }, { merge: true });
    audit(
      { action: 'delivery.created', actorId: ctx.uid, actorRole: 'patient', bookingId: bookingRef.id, details: { vehicle, size, payer } },
      tx,
    );
    return { bookingId: bookingRef.id, duplicate: false };
  });
  if (!result.duplicate) await runDispatchRound(result.bookingId);
  return { ...result, fare };
});
