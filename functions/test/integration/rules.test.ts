import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { after, before, beforeEach, describe, it } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { addDoc, collection, doc, getDoc, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';

let env: RulesTestEnvironment;
const PHONE = { phone_number: '+9779811111111' };

function as(uid: string, claims: Record<string, unknown> = PHONE) {
  return env.authenticatedContext(uid, claims).firestore();
}

describe('firestore.rules', () => {
  before(async () => {
    const [host, port] = String(process.env.FIRESTORE_EMULATOR_HOST).split(':');
    env = await initializeTestEnvironment({
      projectId: 'demo-ambulink-rules',
      firestore: {
        host,
        port: Number(port),
        rules: readFileSync(resolve(__dirname, '../../../../firestore.rules'), 'utf8'),
      },
    });
  });
  after(async () => env.cleanup());
  beforeEach(async () => {
    await env.clearFirestore();
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, 'bookings/b1'), {
        patientId: 'pat',
        driverId: 'drv',
        offeredDriverIds: [],
        status: 'on_the_way',
      });
      await setDoc(doc(db, 'driver_locations/drv'), {
        online: true,
        available: false,
        bookingId: 'b1',
        lat: 27.7,
        lng: 85.3,
        geohash: 'tuvz',
      });
      await setDoc(doc(db, 'driver_locations/other'), { online: true, available: true, bookingId: null, lat: 27.7, lng: 85.3 });
      await setDoc(doc(db, 'drivers/drv'), { uid: 'drv', verificationStatus: 'approved', fullName: 'D' });
      await setDoc(doc(db, 'drivers/newbie'), { uid: 'newbie', verificationStatus: 'unsubmitted', fullName: 'N' });
      await setDoc(doc(db, 'users/pat'), { uid: 'pat', phone: PHONE.phone_number, role: 'patient' });
      await setDoc(doc(db, 'audit_logs/a1'), { action: 'x' });
    });
  });

  it('requires a verified phone to create a profile, and the phone must match the token', async () => {
    await assertFails(setDoc(doc(as('u1', {}), 'users/u1'), { uid: 'u1', phone: '+9779811111111', role: 'patient' }));
    await assertFails(setDoc(doc(as('u1'), 'users/u1'), { uid: 'u1', phone: '+9779800000000', role: 'patient' }));
    await assertFails(setDoc(doc(as('u1'), 'users/u1'), { uid: 'u1', phone: PHONE.phone_number, suspended: false }));
    await assertSucceeds(setDoc(doc(as('u1'), 'users/u1'), { uid: 'u1', phone: PHONE.phone_number, role: null, language: 'ne' }));
    await assertFails(setDoc(doc(as('u2'), 'users/u1'), { uid: 'u1', phone: PHONE.phone_number }));
  });

  it('lets a role be chosen once and never escalated or suspended by the client', async () => {
    await assertFails(updateDoc(doc(as('pat'), 'users/pat'), { role: 'driver' }));
    await assertFails(updateDoc(doc(as('pat'), 'users/pat'), { suspended: false }));
    await assertSucceeds(updateDoc(doc(as('pat'), 'users/pat'), { displayName: 'Sita', language: 'en' }));
    await assertFails(getDoc(doc(as('stranger'), 'users/pat')));
  });

  it('blocks all direct booking writes', async () => {
    await assertFails(setDoc(doc(as('pat'), 'bookings/new'), { patientId: 'pat', status: 'searching' }));
    await assertFails(updateDoc(doc(as('drv'), 'bookings/b1'), { status: 'completed' }));
    await assertSucceeds(getDoc(doc(as('pat'), 'bookings/b1')));
    await assertSucceeds(getDoc(doc(as('drv'), 'bookings/b1')));
    await assertFails(getDoc(doc(as('other'), 'bookings/b1')));
  });

  it('shares the patient live location only with the assigned driver', async () => {
    await assertSucceeds(setDoc(doc(as('pat'), 'bookings/b1/tracking/patient'), { lat: 27.7, lng: 85.3, updatedAt: serverTimestamp() }));
    await assertFails(setDoc(doc(as('drv'), 'bookings/b1/tracking/patient'), { lat: 27.7, lng: 85.3 }));
    await assertSucceeds(getDoc(doc(as('drv'), 'bookings/b1/tracking/patient')));
    await assertFails(getDoc(doc(as('other'), 'bookings/b1/tracking/patient')));
  });

  it('shares a driver location only with the patient of their current booking', async () => {
    await assertSucceeds(getDoc(doc(as('pat'), 'driver_locations/drv')));
    await assertFails(getDoc(doc(as('pat'), 'driver_locations/other')));
    await assertFails(getDoc(doc(as('random'), 'driver_locations/drv')));
  });

  it('lets an online driver move their position but not change availability or booking', async () => {
    const db = as('drv');
    await assertSucceeds(updateDoc(doc(db, 'driver_locations/drv'), { lat: 27.71, lng: 85.31, geohash: 'tuvz1', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, 'driver_locations/drv'), { available: true }));
    await assertFails(updateDoc(doc(db, 'driver_locations/drv'), { bookingId: null }));
    await assertFails(updateDoc(doc(db, 'driver_locations/drv'), { lat: 200, lng: 85, geohash: 'x' }));
    await assertFails(updateDoc(doc(as('pat'), 'driver_locations/drv'), { lat: 27.7, lng: 85.3, geohash: 'x' }));
  });

  it('prevents drivers from self-approving and locks documents after submission', async () => {
    await assertFails(updateDoc(doc(as('newbie'), 'drivers/newbie'), { verificationStatus: 'approved' }));
    await assertSucceeds(updateDoc(doc(as('newbie'), 'drivers/newbie'), { licenseNumber: '01-06-123456' }));
    await assertFails(updateDoc(doc(as('drv'), 'drivers/drv'), { licenseNumber: 'changed' }));
    await assertSucceeds(updateDoc(doc(as('drv'), 'drivers/drv'), { emergencyContactName: 'Hari', emergencyContactPhone: '+9779800000000' }));
    await assertFails(
      setDoc(doc(as('x'), 'drivers/x'), { uid: 'x', fullName: 'X', phone: PHONE.phone_number, verificationStatus: 'approved' }),
    );
  });

  it('validates emergency contacts and complaints', async () => {
    const db = as('pat');
    await assertSucceeds(addDoc(collection(db, 'users/pat/emergency_contacts'), { name: 'Mum', phone: '+9779800000001', relation: 'Mother' }));
    await assertFails(addDoc(collection(db, 'users/pat/emergency_contacts'), { name: 'Mum', phone: 'call me' }));
    await assertFails(addDoc(collection(as('x'), 'users/pat/emergency_contacts'), { name: 'Mum', phone: '+9779800000001' }));
    await assertSucceeds(
      addDoc(collection(db, 'complaints'), { userId: 'pat', userRole: 'patient', category: 'driver', message: 'Driver was rude', status: 'open', createdAt: serverTimestamp() }),
    );
    await assertFails(addDoc(collection(db, 'complaints'), { userId: 'pat', category: 'driver', message: 'Rude', status: 'resolved' }));
  });

  it('restricts audit logs and service areas to admins', async () => {
    await assertFails(getDoc(doc(as('pat'), 'audit_logs/a1')));
    await assertSucceeds(getDoc(doc(as('boss', { admin: true }), 'audit_logs/a1')));
    const area = { name: 'Kathmandu Valley', centerLat: 27.7, centerLng: 85.32, radiusKm: 25, active: true };
    await assertFails(setDoc(doc(as('pat'), 'service_areas/ktm'), area));
    await assertSucceeds(setDoc(doc(as('boss', { admin: true }), 'service_areas/ktm'), area));
    await assertSucceeds(getDoc(doc(as('pat'), 'service_areas/ktm')));
  });
});
