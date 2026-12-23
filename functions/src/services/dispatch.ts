import { logger } from 'firebase-functions';
import { getFunctions } from 'firebase-admin/functions';
import { DocumentData, Transaction } from 'firebase-admin/firestore';
import { distanceBetween, geohashQueryBounds } from 'geofire-common';
import {
  dispatchPolicyFor,
  DriverCandidate,
  radiusForRound,
  searchExpired,
  selectCandidates,
} from '../domain/dispatch';
import { AmbulanceType, Condition, LatLng, RequestedAmbulanceType, RideVehicle, Service, VehicleKind } from '../domain/types';
import { audit } from '../lib/audit';
import { col, db, FieldValue, REGION, Timestamp, toMillis } from '../lib/firebase';
import { byService, messages } from '../lib/messages';
import { notifyUsers } from '../lib/notify';

/** Upper bound on drivers who may simultaneously hold an open offer for one booking. */
const MAX_OPEN_OFFERS = 15;

/** Fetches available drivers within `radiusKm` using geohash range queries. */
export async function findCandidates(center: LatLng, radiusKm: number): Promise<DriverCandidate[]> {
  const bounds = geohashQueryBounds([center.lat, center.lng], radiusKm * 1000);
  const snaps = await Promise.all(
    bounds.map(([start, end]) =>
      col
        .driverLocations()
        .where('available', '==', true)
        .orderBy('geohash')
        .startAt(start)
        .endAt(end)
        .limit(100)
        .get(),
    ),
  );
  const seen = new Map<string, DriverCandidate>();
  for (const snap of snaps) {
    for (const doc of snap.docs) {
      if (seen.has(doc.id)) continue;
      const d = doc.data();
      if (typeof d.lat !== 'number' || typeof d.lng !== 'number') continue;
      seen.set(doc.id, {
        driverId: doc.id,
        distanceKm: distanceBetween([d.lat, d.lng], [center.lat, center.lng]),
        ambulanceType: d.ambulanceType as AmbulanceType,
        vehicleKind: (d.vehicleKind ?? 'ambulance') as VehicleKind,
        updatedAtMs: toMillis(d.updatedAt),
        available: d.available === true,
        verified: d.verified === true,
        online: d.online === true,
      });
    }
  }
  return [...seen.values()];
}

/** Clears the patient's active-booking pointer if it still refers to this booking. */
export async function releasePatient(tx: Transaction, patientId: string, bookingId: string): Promise<void> {
  const ref = col.patients().doc(patientId);
  const snap = await tx.get(ref);
  if (snap.exists && snap.get('activeBookingId') === bookingId) {
    tx.update(ref, { activeBookingId: null, updatedAt: FieldValue.serverTimestamp() });
  }
}

export async function enqueueTimeout(bookingId: string, round: number, delaySec: number, attempt = 0): Promise<void> {
  try {
    const queue = getFunctions().taskQueue(`locations/${REGION}/functions/dispatchTimeout`);
    await queue.enqueue(
      { bookingId, round, attempt },
      { scheduleDelaySeconds: Math.ceil(delaySec), id: `${bookingId}-r${round}-a${attempt}` },
    );
  } catch (err) {
    // The dispatchSweeper schedule picks up expired offers if a task cannot be enqueued.
    logger.warn('Could not enqueue dispatch timeout; sweeper will handle it', { bookingId, round, err: String(err) });
  }
}

/** Cancels a search that ran out of time and tells the patient to call emergency services. */
async function expireSearch(bookingId: string): Promise<void> {
  const ref = col.bookings().doc(bookingId);
  let patientId = '';
  let lastOffered: string[] = [];
  let service: Service = 'ambulance';
  const done = await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists || snap.get('status') !== 'searching') return false;
    patientId = snap.get('patientId');
    lastOffered = snap.get('offeredDriverIds') ?? [];
    service = (snap.get('service') ?? 'ambulance') as Service;
    await releasePatient(tx, patientId, bookingId);
    const now = Timestamp.now();
    tx.update(ref, {
      status: 'cancelled',
      cancelReason: 'no_driver_available',
      cancelledBy: 'system',
      cancelledAt: now,
      offeredDriverIds: [],
      offerExpiresAt: null,
      updatedAt: now,
      statusHistory: FieldValue.arrayUnion({ status: 'cancelled', at: now, by: 'system' }),
    });
    audit({ action: 'booking.no_driver_available', actorId: null, actorRole: 'system', bookingId }, tx);
    return true;
  });
  if (!done) return;
  await Promise.all([
    notifyUsers([patientId], { type: 'booking_cancelled', bookingId, priority: 'high', ...byService(service as Service, messages.noDriver, messages.noRider, messages.noCourier) }),
    notifyUsers(lastOffered, { type: 'booking_taken', bookingId, inbox: false, priority: 'normal', ...messages.requestTaken() }),
  ]);
}

/**
 * Runs one dispatch round for a booking that is still searching:
 * expands the radius until eligible drivers are found, offers the request to
 * the nearest batch (size depends on condition), notifies them and schedules
 * a timeout that triggers the next round. Idempotent: if `expectedRound` is
 * given and the booking has moved on, it does nothing.
 */
export async function runDispatchRound(
  bookingId: string,
  opts: { expectedRound?: number; onlyIfExpired?: boolean } = {},
): Promise<'done' | 'skipped' | { notExpiredForMs: number }> {
  const ref = col.bookings().doc(bookingId);
  const snap = await ref.get();
  if (!snap.exists) return 'skipped';
  const b = snap.data() as DocumentData;
  if (b.status !== 'searching') return 'skipped';
  if (opts.expectedRound !== undefined && b.dispatchRound !== opts.expectedRound) return 'skipped';

  const now = Date.now();
  if (opts.onlyIfExpired && b.offerExpiresAt) {
    const remaining = toMillis(b.offerExpiresAt) - now;
    if (remaining > 500) return { notExpiredForMs: remaining };
  }
  const condition = b.condition as Condition;
  const service = (b.service ?? 'ambulance') as Service;
  const rideVehicle = (b.rideVehicle ?? null) as RideVehicle | null;
  if (searchExpired(condition, toMillis(b.createdAt), now, service)) {
    await expireSearch(bookingId);
    return 'done';
  }

  const policy = dispatchPolicyFor(service, condition);
  const rejected: string[] = b.rejectedDriverIds ?? [];
  const alreadyNotified: string[] = b.notifiedDriverIds ?? [];
  const excluded = new Set([...rejected, ...alreadyNotified]);
  const pickup: LatLng = { lat: b.pickup.lat, lng: b.pickup.lng };

  // Search outward: try successive radii within this invocation so an empty
  // inner ring doesn't waste a whole timeout period.
  let round: number = b.dispatchRound ?? 0;
  let selected: DriverCandidate[] = [];
  let radiusKm = radiusForRound(policy, round + 1);
  const maxRadius = policy.radiiKm[policy.radiiKm.length - 1];
  const pool = await findCandidates(pickup, maxRadius);
  do {
    round += 1;
    radiusKm = radiusForRound(policy, round);
    selected = selectCandidates({
      candidates: pool,
      radiusKm,
      batchSize: policy.batchSize,
      requestedType: b.ambulanceType as RequestedAmbulanceType,
      condition,
      excludedDriverIds: excluded,
      nowMs: now,
      service,
      rideVehicle,
    });
  } while (selected.length === 0 && round < policy.radiiKm.length);

  const newIds = selected.map((c) => c.driverId);
  const stillOpen = (b.offeredDriverIds ?? []).filter((id: string) => !rejected.includes(id));
  const offered = [...new Set([...newIds, ...stillOpen])].slice(0, MAX_OPEN_OFFERS);
  const delaySec = newIds.length > 0 ? policy.offerTimeoutSec : policy.retryDelaySec;
  const expiresAt = Timestamp.fromMillis(now + delaySec * 1000);
  const prevRound = b.dispatchRound ?? 0;

  const committed = await db.runTransaction(async (tx) => {
    const cur = await tx.get(ref);
    if (!cur.exists || cur.get('status') !== 'searching' || (cur.get('dispatchRound') ?? 0) !== prevRound) {
      return false;
    }
    tx.update(ref, {
      dispatchRound: round,
      searchRadiusKm: radiusKm,
      offeredDriverIds: offered,
      ...(newIds.length ? { notifiedDriverIds: FieldValue.arrayUnion(...newIds) } : {}),
      offerExpiresAt: expiresAt,
      lastDispatchAt: Timestamp.fromMillis(now),
      nearbyDriversFound: newIds.length,
      updatedAt: Timestamp.fromMillis(now),
    });
    return true;
  });
  if (!committed) return 'skipped';

  logger.info('dispatch round', { bookingId, service, condition, round, radiusKm, offered: newIds.length });

  await Promise.all([
    ...selected.map((c) =>
      notifyUsers([c.driverId], {
        type: 'booking_offer',
        bookingId,
        priority: service !== 'ambulance' ? 'high' : condition === 'critical' ? 'emergency' : 'high',
        data: service !== 'ambulance' ? { service, rideVehicle: rideVehicle ?? '' } : { condition, caseType: b.caseType ?? 'medical' },
        ...byService(
          service,
          () => messages.newRequest(condition, c.distanceKm, b.caseType ?? 'medical', b.injuredCount ?? 1),
          () => messages.newRide(rideVehicle ?? 'bike', c.distanceKm, b.fareEstimate?.amount ?? null),
          () => messages.newDelivery(rideVehicle ?? 'bike', c.distanceKm, b.fareEstimate?.amount ?? null, b.packageSize ?? 'small'),
        ),
      }),
    ),
    enqueueTimeout(bookingId, round, delaySec),
  ]);
  return 'done';
}
