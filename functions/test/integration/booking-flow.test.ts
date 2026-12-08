import assert from 'node:assert/strict';
import { after, before, describe, it } from 'node:test';
import { doc, getDoc } from 'firebase/firestore';
import {
  admin,
  clearAll,
  Client,
  expectCode,
  KTM,
  makeClient,
  offset,
  seedApprovedDriver,
  seedPatient,
  TEACHING_HOSPITAL,
} from './helpers';

const clients: Client[] = [];
async function client(opts?: Parameters<typeof makeClient>[0]) {
  const c = await makeClient(opts);
  clients.push(c);
  return c;
}

/** Isolate tests: drivers created by earlier tests stop being available. */
async function offlineEveryone() {
  const locs = await admin.db.collection('driver_locations').get();
  await Promise.all(locs.docs.map((d) => d.ref.update({ available: false })));
}

describe('booking + dispatch flow (emulator)', () => {
  before(clearAll);
  after(async () => {
    await Promise.all(clients.map((c) => c.close()));
  });

  it('critical request is offered to nearby drivers; only one driver can accept', async () => {
    const patient = await client();
    const d1 = await client();
    const d2 = await client();
    const farDriver = await client();
    await seedPatient(patient);
    await seedApprovedDriver(d1, offset(KTM, 1));
    await seedApprovedDriver(d2, offset(KTM, 2));
    await seedApprovedDriver(farDriver, offset(KTM, 80)); // outside every radius

    const { bookingId } = await patient.call<{ bookingId: string }>('createBooking', {
      condition: 'critical',
      pickup: KTM,
      destination: TEACHING_HOSPITAL,
      clientRequestId: 'crit-1',
    });
    const b = (await admin.db.doc(`bookings/${bookingId}`).get()).data()!;
    assert.equal(b.status, 'searching');
    assert.equal(b.priority, 1);
    assert.deepEqual([...b.offeredDriverIds].sort(), [d1.uid, d2.uid].sort());
    assert.ok(!b.offeredDriverIds.includes(farDriver.uid));
    assert.equal(b.payment.method, 'cash');
    assert.equal(b.fareEstimate.currency, 'NPR');

    // Offered driver can read the request; an unrelated driver cannot.
    assert.ok((await getDoc(doc(d1.db, 'bookings', bookingId))).exists());
    await expectCode(getDoc(doc(farDriver.db, 'bookings', bookingId)), 'permission-denied');

    // Retrying the same request id is idempotent (no duplicate booking).
    const again = await patient.call<{ bookingId: string; duplicate: boolean }>('createBooking', {
      condition: 'critical',
      pickup: KTM,
      clientRequestId: 'crit-1',
    });
    assert.equal(again.bookingId, bookingId);
    assert.equal(again.duplicate, true);
    // A different request while one is active is refused.
    await expectCode(patient.call('createBooking', { condition: 'normal', pickup: KTM, destination: TEACHING_HOSPITAL }), 'already-exists');

    // Race: both drivers accept at the same time; exactly one wins.
    const results = await Promise.allSettled([
      d1.call('acceptBooking', { bookingId }),
      d2.call('acceptBooking', { bookingId }),
    ]);
    const wins = results.filter((r) => r.status === 'fulfilled');
    assert.equal(wins.length, 1, JSON.stringify(results.map((r) => r.status)));
    const accepted = (await admin.db.doc(`bookings/${bookingId}`).get()).data()!;
    assert.equal(accepted.status, 'accepted');
    const winner = accepted.driverId === d1.uid ? d1 : d2;
    const loser = winner === d1 ? d2 : d1;
    assert.equal(accepted.offeredDriverIds.length, 0);
    assert.ok(accepted.driverEta.minutes >= 1);

    // Patient can see the assigned driver's live location, the losing driver can't see the booking any more.
    assert.ok((await getDoc(doc(patient.db, 'driver_locations', winner.uid))).exists());
    await expectCode(getDoc(doc(patient.db, 'driver_locations', loser.uid)), 'permission-denied');
    await expectCode(getDoc(doc(loser.db, 'bookings', bookingId)), 'permission-denied');

    // Drivers cannot skip steps.
    await expectCode(winner.call('updateTripStatus', { bookingId, status: 'picked_up' }), 'failed-precondition');
    // Driver cannot go offline during a trip.
    await expectCode(winner.call('setDriverAvailability', { online: false }), 'failed-precondition');
    for (const s of ['on_the_way', 'arrived', 'picked_up']) {
      await winner.call('updateTripStatus', { bookingId, status: s });
    }
    // Patient cannot cancel after pickup.
    await expectCode(patient.call('cancelBooking', { bookingId }), 'failed-precondition');
    await winner.call('updateTripStatus', { bookingId, status: 'reached_hospital' });
    await winner.call('updateTripStatus', { bookingId, status: 'completed' });

    const done = (await admin.db.doc(`bookings/${bookingId}`).get()).data()!;
    assert.equal(done.status, 'completed');
    assert.ok(done.completedAt);
    assert.deepEqual(
      done.statusHistory.map((h: { status: string }) => h.status),
      ['searching', 'accepted', 'on_the_way', 'arrived', 'picked_up', 'reached_hospital', 'completed'],
    );
    const loc = (await admin.db.doc(`driver_locations/${winner.uid}`).get()).data()!;
    assert.equal(loc.bookingId, null);
    assert.equal(loc.available, true);
    const p = (await admin.db.doc(`patients/${patient.uid}`).get()).data()!;
    assert.equal(p.activeBookingId, null);

    // Cash payment is pending until the driver records it.
    assert.equal((await admin.db.doc(`payments/${bookingId}`).get()).get('status'), 'pending_collection');
    await expectCode(loser.call('confirmCashPayment', { bookingId, amount: 800 }), 'not-found');
    await winner.call('confirmCashPayment', { bookingId, amount: 800 });
    assert.equal((await admin.db.doc(`payments/${bookingId}`).get()).get('status'), 'collected');

    await patient.call('rateTrip', { bookingId, rating: 5, comment: 'Fast and careful' });
    await expectCode(patient.call('rateTrip', { bookingId, rating: 4 }), 'already-exists');
    assert.equal((await admin.db.doc(`drivers/${winner.uid}`).get()).get('rating'), 5);

    const audits = await admin.db.collection('audit_logs').where('bookingId', '==', bookingId).get();
    const actions = audits.docs.map((d) => d.get('action'));
    assert.ok(actions.includes('booking.critical_created'));
    assert.ok(actions.includes('booking.accepted'));
    assert.ok(actions.includes('payment.cash_collected'));
  });

  it('rejection moves the request to the next driver; cancel frees the driver', async () => {
    await offlineEveryone();
    const patient = await client();
    const near = await client();
    const next = await client();
    await seedPatient(patient);
    await seedApprovedDriver(near, offset(KTM, -0.5));
    await seedApprovedDriver(next, offset(KTM, -7)); // beyond 5 km first ring

    const { bookingId } = await patient.call<{ bookingId: string }>('createBooking', {
      condition: 'normal',
      pickup: KTM,
      destination: TEACHING_HOSPITAL,
    });
    let b = (await admin.db.doc(`bookings/${bookingId}`).get()).data()!;
    assert.deepEqual(b.offeredDriverIds, [near.uid]);
    assert.equal(b.searchRadiusKm, 5);

    await near.call('rejectBooking', { bookingId });
    b = (await admin.db.doc(`bookings/${bookingId}`).get()).data()!;
    assert.deepEqual(b.offeredDriverIds, [next.uid]);
    assert.ok(b.rejectedDriverIds.includes(near.uid));
    await expectCode(near.call('acceptBooking', { bookingId }), 'failed-precondition');

    await next.call('acceptBooking', { bookingId });
    await patient.call('cancelBooking', { bookingId, reason: 'found_other_transport' });
    b = (await admin.db.doc(`bookings/${bookingId}`).get()).data()!;
    assert.equal(b.status, 'cancelled');
    assert.equal(b.cancelledBy, 'patient');
    const loc = (await admin.db.doc(`driver_locations/${next.uid}`).get()).data()!;
    assert.equal(loc.available, true);
    assert.equal(loc.bookingId, null);
  });

  it('enforces phone verification, roles, verification and admin access', async () => {
    const noPhone = await client({ phone: null });
    await expectCode(noPhone.call('createBooking', { condition: 'critical', pickup: KTM }), 'failed-precondition');

    const unverifiedDriver = await client();
    await admin.db.doc(`drivers/${unverifiedDriver.uid}`).set({ uid: unverifiedDriver.uid, verificationStatus: 'pending' });
    await admin.db.doc(`ambulances/${unverifiedDriver.uid}`).set({ driverId: unverifiedDriver.uid, type: 'basic', registrationNumber: 'X' });
    await expectCode(unverifiedDriver.call('setDriverAvailability', { online: true, lat: KTM.lat, lng: KTM.lng }), 'failed-precondition');

    // A driver account cannot book as a patient.
    await admin.db.doc(`users/${unverifiedDriver.uid}`).set({ role: 'driver' });
    await expectCode(unverifiedDriver.call('createBooking', { condition: 'critical', pickup: KTM }), 'permission-denied');

    const patient = await client();
    await seedPatient(patient);
    await expectCode(patient.call('adminGetStats'), 'permission-denied');
    await expectCode(patient.call('createBooking', { condition: 'severe', pickup: KTM }), 'invalid-argument');
    await expectCode(patient.call('createBooking', { condition: 'normal', pickup: KTM }), 'invalid-argument');

    const adminUser = await client({ admin: true });
    const stats = await adminUser.call<{ users: number }>('adminGetStats');
    assert.ok(stats.users >= 1);

    // Admin approves a pending driver, then suspends them.
    await adminUser.call('adminReviewDriver', { driverId: unverifiedDriver.uid, decision: 'approve' });
    assert.equal((await admin.db.doc(`drivers/${unverifiedDriver.uid}`).get()).get('verificationStatus'), 'approved');
    await adminUser.call('adminSetUserSuspended', { uid: unverifiedDriver.uid, suspended: true, reason: 'Fraud test' });
    assert.equal((await admin.auth.getUser(unverifiedDriver.uid)).disabled, true);
    await adminUser.call('adminSetUserSuspended', { uid: unverifiedDriver.uid, suspended: false });
    assert.equal((await admin.auth.getUser(unverifiedDriver.uid)).disabled, false);
  });

  it('no available driver: critical search stays open with no offers', async () => {
    const patient = await client();
    await seedPatient(patient);
    await offlineEveryone();
    const { bookingId } = await patient.call<{ bookingId: string }>('createBooking', { condition: 'critical', pickup: KTM });
    const b = (await admin.db.doc(`bookings/${bookingId}`).get()).data()!;
    assert.equal(b.status, 'searching');
    assert.equal(b.offeredDriverIds.length, 0);
    assert.equal(b.searchRadiusKm, 40);
    assert.ok(b.offerExpiresAt);
    await patient.call('cancelBooking', { bookingId, reason: 'emergency_services_called' });
  });

  it('account recovery request is accepted without sign-in and rate limited', async () => {
    const { initializeApp, deleteApp } = await import('firebase/app');
    const { getFunctions, connectFunctionsEmulator, httpsCallable } = await import('firebase/functions');
    const app = initializeApp({ projectId: 'demo-ambulink', apiKey: 'fake' }, 'anon');
    const fns = getFunctions(app, 'asia-south1');
    connectFunctionsEmulator(fns, '127.0.0.1', 5001);
    const call = httpsCallable(fns, 'requestAccountRecovery');
    const body = { registeredPhone: '+9779800000001', contactPhone: '+9779800000002', fullName: 'Ram Bahadur' };
    for (let i = 0; i < 3; i++) await call(body);
    await expectCode(call(body), 'resource-exhausted');
    await deleteApp(app);
  });
});
