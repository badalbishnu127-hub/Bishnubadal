import { AmbulanceType, Condition, RequestedAmbulanceType } from './types';

/**
 * Dispatch policy per patient condition.
 *
 *  - radiiKm: search radius for each round; the last radius repeats.
 *  - batchSize: how many drivers receive the offer simultaneously. The first
 *    driver to accept wins (enforced by a Firestore transaction).
 *  - offerTimeoutSec: how long drivers have to respond before the next round.
 *  - retryDelaySec: wait before searching again when nobody is available.
 *  - maxSearchMinutes: after this the booking is cancelled as
 *    `no_driver_available` and the patient is told to call emergency services.
 */
export interface DispatchPolicy {
  radiiKm: number[];
  batchSize: number;
  offerTimeoutSec: number;
  retryDelaySec: number;
  maxSearchMinutes: number;
}

export const DISPATCH_POLICIES: Record<Condition, DispatchPolicy> = {
  critical: { radiiKm: [5, 10, 20, 40], batchSize: 6, offerTimeoutSec: 25, retryDelaySec: 20, maxSearchMinutes: 20 },
  medium: { radiiKm: [5, 10, 20], batchSize: 3, offerTimeoutSec: 35, retryDelaySec: 30, maxSearchMinutes: 20 },
  normal: { radiiKm: [5, 10, 15], batchSize: 2, offerTimeoutSec: 45, retryDelaySec: 45, maxSearchMinutes: 25 },
};

/** Location fixes older than this are treated as stale and the driver is skipped. */
export const DRIVER_LOCATION_MAX_AGE_SEC = 180;

export interface DriverCandidate {
  driverId: string;
  distanceKm: number;
  ambulanceType: AmbulanceType;
  updatedAtMs: number;
  available: boolean;
  verified: boolean;
  online: boolean;
}

export function radiusForRound(policy: DispatchPolicy, round: number): number {
  const idx = Math.min(Math.max(round, 1) - 1, policy.radiiKm.length - 1);
  return policy.radiiKm[idx];
}

/** Whether an ambulance of `actual` type satisfies a request for `requested`. */
export function typeMatches(requested: RequestedAmbulanceType, actual: AmbulanceType, condition: Condition): boolean {
  if (requested === 'any') {
    // Never send a mortuary van to a living patient request without explicit choice.
    return actual !== 'mortuary';
  }
  if (requested === actual) return true;
  // Higher-capability vehicles can serve lower-capability requests in an emergency.
  if (condition === 'critical' && requested === 'basic') return actual === 'advanced' || actual === 'icu';
  if (requested === 'advanced') return actual === 'icu';
  return false;
}

/**
 * Picks the drivers to offer this round: eligible, fresh, not previously
 * excluded, inside the radius, nearest first.
 */
export function selectCandidates(params: {
  candidates: DriverCandidate[];
  radiusKm: number;
  batchSize: number;
  requestedType: RequestedAmbulanceType;
  condition: Condition;
  excludedDriverIds: Iterable<string>;
  nowMs: number;
}): DriverCandidate[] {
  const excluded = new Set(params.excludedDriverIds);
  const maxAgeMs = DRIVER_LOCATION_MAX_AGE_SEC * 1000;
  return params.candidates
    .filter(
      (c) =>
        c.online &&
        c.available &&
        c.verified &&
        !excluded.has(c.driverId) &&
        params.nowMs - c.updatedAtMs <= maxAgeMs &&
        c.distanceKm <= params.radiusKm &&
        typeMatches(params.requestedType, c.ambulanceType, params.condition),
    )
    .sort((a, b) => a.distanceKm - b.distanceKm)
    .slice(0, params.batchSize);
}

export function searchExpired(condition: Condition, createdAtMs: number, nowMs: number): boolean {
  return nowMs - createdAtMs > DISPATCH_POLICIES[condition].maxSearchMinutes * 60_000;
}
