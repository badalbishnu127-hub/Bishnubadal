import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { DISPATCH_POLICIES, dispatchPolicyFor, DriverCandidate, radiusForRound, RIDE_DISPATCH_POLICY, searchExpired, selectCandidates, typeMatches } from '../../src/domain/dispatch';
import { DEFAULT_RIDE_TARIFFS, DEFAULT_TARIFFS, estimateDeliveryFare, estimateFare, estimateRideFare, mergeTariffs, PACKAGE_SURCHARGE } from '../../src/domain/fare';
import { approxEtaMinutes, coarsen, haversineKm, isValidLatLng } from '../../src/domain/geo';
import { canDriverTransition, canDriverWithdraw, canPatientCancel, isActive } from '../../src/domain/status';
import { accountDeletionBlocker, modeSwitchBlocker } from '../../src/domain/mode';
import * as v from '../../src/domain/validation';
import { bookingPriority, DRIVING_EXPERIENCE, isStillValid } from '../../src/domain/types';

const KATHMANDU = { lat: 27.7172, lng: 85.324 };
const POKHARA = { lat: 28.2096, lng: 83.9856 };

describe('geo', () => {
  it('computes Kathmandu–Pokhara distance (~143 km straight line)', () => {
    const d = haversineKm(KATHMANDU, POKHARA);
    assert.ok(d > 138 && d < 148, `got ${d}`);
  });
  it('coarsens coordinates to 3 decimals', () => {
    assert.deepEqual(coarsen({ lat: 27.717249, lng: 85.323961 }), { lat: 27.717, lng: 85.324 });
  });
  it('validates lat/lng', () => {
    assert.equal(isValidLatLng({ lat: 27.7, lng: 85.3 }), true);
    assert.equal(isValidLatLng({ lat: 91, lng: 0 }), false);
    assert.equal(isValidLatLng({ lat: '27', lng: 85 }), false);
    assert.equal(isValidLatLng({ lat: NaN, lng: 85 }), false);
  });
  it('eta is at least one minute', () => {
    assert.equal(approxEtaMinutes(0), 1);
    assert.equal(approxEtaMinutes(25), 60);
  });
});

describe('status machine', () => {
  it('allows the driver to advance one step at a time', () => {
    assert.ok(canDriverTransition('accepted', 'on_the_way'));
    assert.ok(canDriverTransition('on_the_way', 'arrived'));
    assert.ok(canDriverTransition('arrived', 'picked_up'));
    assert.ok(canDriverTransition('picked_up', 'reached_hospital'));
    assert.ok(canDriverTransition('reached_hospital', 'completed'));
    assert.ok(canDriverTransition('picked_up', 'completed'));
  });
  it('blocks skipping and going backwards', () => {
    assert.equal(canDriverTransition('accepted', 'picked_up'), false);
    assert.equal(canDriverTransition('arrived', 'on_the_way'), false);
    assert.equal(canDriverTransition('searching', 'accepted'), false);
    assert.equal(canDriverTransition('completed', 'cancelled'), false);
  });
  it('patients may cancel only before pickup', () => {
    assert.ok(canPatientCancel('searching'));
    assert.ok(canPatientCancel('arrived'));
    assert.equal(canPatientCancel('picked_up'), false);
    assert.equal(canPatientCancel('completed'), false);
  });
  it('drivers may withdraw only before pickup', () => {
    assert.ok(canDriverWithdraw('on_the_way'));
    assert.equal(canDriverWithdraw('picked_up'), false);
  });
  it('active statuses', () => {
    assert.ok(isActive('reached_hospital'));
    assert.equal(isActive('completed'), false);
    assert.equal(isActive('cancelled'), false);
  });
});

describe('fare', () => {
  it('charges base fare within included distance', () => {
    const f = estimateFare(2, 'basic');
    assert.equal(f.amount, DEFAULT_TARIFFS.basic.baseFare);
    assert.equal(f.currency, 'NPR');
  });
  it('adds per-km beyond included distance and rounds to 10', () => {
    const f = estimateFare(10.3, 'basic', DEFAULT_TARIFFS, false);
    // 500 + 7.3*40 = 792 -> 790
    assert.equal(f.amount, 790);
    assert.ok(f.low <= f.amount && f.high >= f.amount);
  });
  it('treats "any" as basic', () => {
    assert.equal(estimateFare(5, 'any').tariffType, 'basic');
  });
  it('merges admin overrides and ignores invalid values', () => {
    const t = mergeTariffs({ basic: { baseFare: 700, perKm: -5 }, icu: 'bad' });
    assert.equal(t.basic.baseFare, 700);
    assert.equal(t.basic.perKm, DEFAULT_TARIFFS.basic.perKm);
    assert.deepEqual(t.icu, DEFAULT_TARIFFS.icu);
  });
});

describe('dispatch selection', () => {
  const now = 1_700_000_000_000;
  const mk = (id: string, km: number, extra: Partial<DriverCandidate> = {}): DriverCandidate => ({
    driverId: id,
    distanceKm: km,
    ambulanceType: 'basic',
    updatedAtMs: now - 10_000,
    available: true,
    verified: true,
    online: true,
    ...extra,
  });

  it('critical gets the biggest batch and widest radius', () => {
    assert.ok(DISPATCH_POLICIES.critical.batchSize > DISPATCH_POLICIES.normal.batchSize);
    assert.ok(DISPATCH_POLICIES.critical.offerTimeoutSec < DISPATCH_POLICIES.normal.offerTimeoutSec);
    assert.ok(DISPATCH_POLICIES.critical.radiiKm.at(-1)! > DISPATCH_POLICIES.normal.radiiKm.at(-1)!);
  });

  it('radius grows per round and then stays at the maximum', () => {
    const p = DISPATCH_POLICIES.medium;
    assert.equal(radiusForRound(p, 1), 5);
    assert.equal(radiusForRound(p, 2), 10);
    assert.equal(radiusForRound(p, 3), 20);
    assert.equal(radiusForRound(p, 9), 20);
  });

  it('selects nearest eligible drivers, excluding rejected, stale, unverified and out-of-range', () => {
    const got = selectCandidates({
      candidates: [
        mk('far', 9),
        mk('near', 1),
        mk('mid', 3),
        mk('rejected', 0.5),
        mk('stale', 0.4, { updatedAtMs: now - 10 * 60_000 }),
        mk('unverified', 0.3, { verified: false }),
        mk('busy', 0.2, { available: false }),
        mk('out', 30),
      ],
      radiusKm: 10,
      batchSize: 2,
      requestedType: 'any',
      condition: 'normal',
      excludedDriverIds: ['rejected'],
      nowMs: now,
    });
    assert.deepEqual(got.map((c) => c.driverId), ['near', 'mid']);
  });

  it('type matching: upgrades allowed for critical, mortuary never for "any"', () => {
    assert.ok(typeMatches('any', 'basic', 'normal'));
    assert.equal(typeMatches('any', 'mortuary', 'normal'), false);
    assert.ok(typeMatches('basic', 'icu', 'critical'));
    assert.equal(typeMatches('basic', 'icu', 'normal'), false);
    assert.ok(typeMatches('advanced', 'icu', 'normal'));
    assert.equal(typeMatches('icu', 'basic', 'critical'), false);
  });

  it('search expires after the policy limit', () => {
    const created = now - (DISPATCH_POLICIES.critical.maxSearchMinutes + 1) * 60_000;
    assert.ok(searchExpired('critical', created, now));
    assert.equal(searchExpired('critical', now - 60_000, now), false);
  });
});

describe('validation', () => {
  it('accepts Nepal E.164 numbers and rejects bad ones', () => {
    assert.equal(v.e164('+977 9812345678', 'p'), '+9779812345678');
    assert.throws(() => v.e164('9812345678', 'p'), v.ValidationError);
    assert.throws(() => v.e164('+977abc', 'p'), v.ValidationError);
  });
  it('validates places', () => {
    assert.deepEqual(v.place({ lat: 27.7, lng: 85.3, address: ' Teku ' }, 'x'), { lat: 27.7, lng: 85.3, address: 'Teku' });
    assert.throws(() => v.place({ lat: 200, lng: 85 }, 'x'), v.ValidationError);
    assert.throws(() => v.place(null, 'x'), v.ValidationError);
  });
  it('validates condition / type / rating / ids', () => {
    assert.equal(v.condition('critical'), 'critical');
    assert.throws(() => v.condition('severe'), v.ValidationError);
    assert.equal(v.ambulanceType(undefined), 'any');
    assert.throws(() => v.ambulanceType('helicopter'), v.ValidationError);
    assert.equal(v.rating(5), 5);
    assert.throws(() => v.rating(6), v.ValidationError);
    assert.throws(() => v.rating(3.5), v.ValidationError);
    assert.throws(() => v.id('../etc', 'id'), v.ValidationError);
  });
  it('limits string length', () => {
    assert.throws(() => v.str('x'.repeat(301), 'notes', { max: 300 }), v.ValidationError);
    assert.equal(v.str('', 'notes', { max: 10, optional: true }), undefined);
  });
});

describe('accident and third-party requests', () => {
  it('defaults to a medical case requested by the patient', () => {
    assert.equal(v.caseType(undefined), 'medical');
    assert.equal(v.requesterRelation(undefined), 'self');
    assert.equal(v.injuredCount(undefined), 1);
  });
  it('accepts accident, family and bystander requests', () => {
    assert.equal(v.caseType('accident'), 'accident');
    assert.equal(v.requesterRelation('known'), 'known');
    assert.equal(v.requesterRelation('bystander'), 'bystander');
    assert.equal(v.injuredCount(4), 4);
  });
  it('rejects unknown values', () => {
    assert.throws(() => v.caseType('fire'));
    assert.throws(() => v.requesterRelation('police'));
    assert.throws(() => v.injuredCount(0));
    assert.throws(() => v.injuredCount(2.5));
    assert.throws(() => v.injuredCount(99));
  });
  it('serves accidents just ahead of medical cases of the same condition', () => {
    assert.ok(bookingPriority('critical', 'accident') < bookingPriority('critical', 'medical'));
    assert.ok(bookingPriority('medium', 'accident') < bookingPriority('medium', 'medical'));
    // never ahead of a more severe condition
    assert.ok(bookingPriority('critical', 'medical') < bookingPriority('medium', 'accident'));
    assert.ok(bookingPriority('medium', 'medical') < bookingPriority('normal', 'accident'));
  });
});

describe('driver document validity', () => {
  it('treats only future dates as valid', () => {
    const now = Date.UTC(2026, 11, 17);
    assert.equal(isStillValid(new Date(Date.UTC(2027, 0, 1)), now), true);
    assert.equal(isStillValid(new Date(Date.UTC(2026, 0, 1)), now), false);
    assert.equal(isStillValid({ toMillis: () => now + 1000 }, now), true);
    assert.equal(isStillValid(null, now), false);
    assert.equal(isStillValid(undefined, now), false);
  });
  it('lists the experience ranges the app offers', () => {
    assert.deepEqual([...DRIVING_EXPERIENCE], ['lt1', '1-2', '3-5', '6-10', '10+']);
  });
});

describe('patient / driver mode switch', () => {
  it('allows switching when nothing is in progress', () => {
    assert.equal(modeSwitchBlocker('driver', {}), null);
    assert.equal(modeSwitchBlocker('patient', { driverTripBookingId: null }), null);
  });
  it('blocks leaving a request or a trip half-way', () => {
    assert.ok(modeSwitchBlocker('driver', { patientActiveBookingId: 'b1' }));
    assert.ok(modeSwitchBlocker('patient', { driverTripBookingId: 'b2' }));
  });
});

describe('account deletion', () => {
  it('is blocked during an active request or trip', () => {
    assert.match(accountDeletionBlocker({ patientActiveBookingId: 'b1' }) ?? '', /active ambulance request/);
    assert.match(accountDeletionBlocker({ driverTripBookingId: 'b2' }) ?? '', /on a trip/);
    assert.equal(accountDeletionBlocker({}), null);
  });
});

describe('ride sharing', () => {
  const base = { available: true, verified: true, online: true, ambulanceType: 'basic' as const };
  it('sends rides only to the chosen vehicle and ambulance requests only to ambulances', () => {
    const now = Date.now();
    const candidates = [
      { ...base, driverId: 'amb', distanceKm: 1, updatedAtMs: now },
      { ...base, driverId: 'bike', vehicleKind: 'bike' as const, distanceKm: 1.2, updatedAtMs: now },
      { ...base, driverId: 'car', vehicleKind: 'car' as const, distanceKm: 1.5, updatedAtMs: now },
    ];
    const common = { candidates, radiusKm: 5, batchSize: 5, requestedType: 'any' as const, condition: 'normal' as const, excludedDriverIds: [], nowMs: now };
    assert.deepEqual(selectCandidates({ ...common, service: 'ride', rideVehicle: 'bike' }).map((c) => c.driverId), ['bike']);
    assert.deepEqual(selectCandidates({ ...common, service: 'ride', rideVehicle: 'car' }).map((c) => c.driverId), ['car']);
    assert.deepEqual(selectCandidates(common).map((c) => c.driverId), ['amb']);
  });
  it('prices bike below car and respects the minimum fare', () => {
    const bike = estimateRideFare(6, 'bike');
    const car = estimateRideFare(6, 'car');
    assert.ok(bike.amount < car.amount);
    assert.equal(estimateRideFare(0.5, 'bike').amount, DEFAULT_RIDE_TARIFFS.bike.minimumFare);
    assert.equal(bike.amount % 5, 0);
  });
  it('uses the short ride search window', () => {
    assert.equal(dispatchPolicyFor('ride', 'critical'), RIDE_DISPATCH_POLICY);
    assert.ok(searchExpired('normal', 0, 9 * 60_000, 'ride'));
    assert.ok(!searchExpired('normal', 0, 9 * 60_000, 'ambulance'));
  });
});

describe('delivery', () => {
  it('goes to the chosen bike/car fleet like rides', () => {
    const now = Date.now();
    const base = { available: true, verified: true, online: true, ambulanceType: 'basic' as const, updatedAtMs: now };
    const candidates = [
      { ...base, driverId: 'amb', distanceKm: 1 },
      { ...base, driverId: 'bike', vehicleKind: 'bike' as const, distanceKm: 1 },
      { ...base, driverId: 'car', vehicleKind: 'car' as const, distanceKm: 1 },
    ];
    const common = { candidates, radiusKm: 5, batchSize: 5, requestedType: 'any' as const, condition: 'normal' as const, excludedDriverIds: [], nowMs: now };
    assert.deepEqual(selectCandidates({ ...common, service: 'delivery', rideVehicle: 'car' }).map((c) => c.driverId), ['car']);
    assert.equal(dispatchPolicyFor('delivery', 'normal'), RIDE_DISPATCH_POLICY);
  });
  it('adds a surcharge for bigger parcels', () => {
    const small = estimateDeliveryFare(5, 'car', 'small');
    const large = estimateDeliveryFare(5, 'car', 'large');
    assert.equal(small.amount, estimateRideFare(5, 'car').amount);
    assert.equal(large.amount - small.amount, PACKAGE_SURCHARGE.large);
  });
});
