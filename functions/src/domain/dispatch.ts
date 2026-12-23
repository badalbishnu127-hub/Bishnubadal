import { AmbulanceType, Condition, RequestedAmbulanceType, RideVehicle, Service, VehicleKind } from './types';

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

/** Ride sharing: small radius, quick offers, short search. */
export const RIDE_DISPATCH_POLICY: DispatchPolicy = {
  radiiKm: [2, 4, 7],
  batchSize: 5,
  offerTimeoutSec: 20,
  retryDelaySec: 20,
  maxSearchMinutes: 8,
};

export function dispatchPolicyFor(service: Service, condition: Condition): DispatchPolicy {
  return service === 'ambulance' ? DISPATCH_POLICIES[condition] : RIDE_DISPATCH_POLICY;
}

/** Location fixes older than this are treated as stale and the driver is skipped. */
export const DRIVER_LOCATION_MAX_AGE_SEC = 180;

export interface DriverCandidate {
  driverId: string;
  distanceKm: number;
  ambulanceType: AmbulanceType;
  /** Missing on drivers registered before ride sharing: treated as 'ambulance'. */
  vehicleKind?: VehicleKind;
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
  service?: Service;
  rideVehicle?: RideVehicle | null;
}): DriverCandidate[] {
  const service = params.service ?? 'ambulance';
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
        vehicleMatches(c, service, params.rideVehicle ?? null, params.requestedType, params.condition),
    )
    .sort((a, b) => a.distanceKm - b.distanceKm)
    .slice(0, params.batchSize);
}

/** Ambulance requests go only to ambulances of a fitting type; rides and deliveries only to the chosen vehicle. */
export function vehicleMatches(
  c: Pick<DriverCandidate, 'vehicleKind' | 'ambulanceType'>,
  service: Service,
  rideVehicle: RideVehicle | null,
  requestedType: RequestedAmbulanceType,
  condition: Condition,
): boolean {
  const kind = c.vehicleKind ?? 'ambulance';
  if (service !== 'ambulance') return rideVehicle != null && kind === rideVehicle;
  return kind === 'ambulance' && typeMatches(requestedType, c.ambulanceType, condition);
}

export function searchExpired(condition: Condition, createdAtMs: number, nowMs: number, service: Service = 'ambulance'): boolean {
  return nowMs - createdAtMs > dispatchPolicyFor(service, condition).maxSearchMinutes * 60_000;
}
