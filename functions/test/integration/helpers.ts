/**
 * Integration test helpers. Run via `npm run test:emulator`, which starts the
 * Auth, Firestore, Functions and Storage emulators for project demo-ambulink.
 */
import { getApps as adminApps, initializeApp as adminInit } from 'firebase-admin/app';
import { getAuth as adminAuth } from 'firebase-admin/auth';
import { getFirestore as adminDb, Timestamp } from 'firebase-admin/firestore';
import { deleteApp, FirebaseApp, initializeApp } from 'firebase/app';
import { connectAuthEmulator, getAuth, signInWithCustomToken } from 'firebase/auth';
import { connectFirestoreEmulator, getFirestore, Firestore } from 'firebase/firestore';
import { connectFunctionsEmulator, getFunctions, httpsCallable } from 'firebase/functions';
import { geohashForLocation } from 'geofire-common';

export const PROJECT_ID = 'demo-ambulink';
export const REGION = 'asia-south1';

if (adminApps().length === 0) adminInit({ projectId: PROJECT_ID });
export const admin = { auth: adminAuth(), db: adminDb() };
export { Timestamp };

export interface Client {
  uid: string;
  app: FirebaseApp;
  db: Firestore;
  call: <T = any>(name: string, data?: unknown) => Promise<T>;
  close: () => Promise<void>;
}

let counter = 0;

export async function clearAll(): Promise<void> {
  await fetch(`http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT_ID}/databases/(default)/documents`, {
    method: 'DELETE',
  });
  await fetch(`http://${process.env.FIREBASE_AUTH_EMULATOR_HOST}/emulator/v1/projects/${PROJECT_ID}/accounts`, {
    method: 'DELETE',
  });
}

/** Creates an Auth user (optionally with a verified phone / admin claim) and a signed-in client. */
export async function makeClient(opts: { phone?: string | null; admin?: boolean } = {}): Promise<Client> {
  counter += 1;
  const uid = `u${Date.now().toString(36)}${counter}`;
  await admin.auth.createUser({
    uid,
    ...(opts.phone === null ? {} : { phoneNumber: opts.phone ?? `+97798${String(10000000 + counter * 7919).slice(-8)}` }),
  });
  if (opts.admin) await admin.auth.setCustomUserClaims(uid, { admin: true });
  const token = await admin.auth.createCustomToken(uid);
  const app = initializeApp({ projectId: PROJECT_ID, apiKey: 'fake-api-key', authDomain: 'localhost' }, `app-${uid}`);
  const auth = getAuth(app);
  connectAuthEmulator(auth, `http://${process.env.FIREBASE_AUTH_EMULATOR_HOST}`, { disableWarnings: true });
  const db = getFirestore(app);
  const [fsHost, fsPort] = String(process.env.FIRESTORE_EMULATOR_HOST).split(':');
  connectFirestoreEmulator(db, fsHost, Number(fsPort));
  const fns = getFunctions(app, REGION);
  connectFunctionsEmulator(fns, '127.0.0.1', 5001);
  await signInWithCustomToken(auth, token);
  return {
    uid,
    app,
    db,
    call: async (name, data) => (await httpsCallable(fns, name)(data ?? {})).data as any,
    close: () => deleteApp(app),
  };
}

export const KTM = { lat: 27.7172, lng: 85.324, address: 'Kathmandu Durbar Square' };
export const TEACHING_HOSPITAL = { lat: 27.7357, lng: 85.3308, address: 'TU Teaching Hospital, Maharajgunj' };

export async function seedPatient(c: Client): Promise<void> {
  await admin.db.doc(`users/${c.uid}`).set({ uid: c.uid, role: 'patient', displayName: 'Test Patient', language: 'en' });
}

/** Seeds an approved driver with an ambulance, then goes online through the real callable. */
export async function seedApprovedDriver(
  c: Client,
  pos: { lat: number; lng: number },
  type = 'basic',
): Promise<void> {
  const rec = await admin.auth.getUser(c.uid);
  await admin.db.doc(`users/${c.uid}`).set({ uid: c.uid, role: 'driver', displayName: `Driver ${c.uid}`, language: 'en' });
  await admin.db.doc(`drivers/${c.uid}`).set({
    uid: c.uid,
    fullName: `Driver ${c.uid}`,
    phone: rec.phoneNumber,
    verificationStatus: 'approved',
    rating: 0,
    ratingCount: 0,
  });
  await admin.db.doc(`ambulances/${c.uid}`).set({ driverId: c.uid, registrationNumber: `BA 1 JHA ${c.uid.slice(-4)}`, type });
  await c.call('setDriverAvailability', { online: true, lat: pos.lat, lng: pos.lng });
}

export function offset(p: { lat: number; lng: number }, dLatKm: number) {
  return { lat: p.lat + dLatKm / 111, lng: p.lng };
}

export function geohash(p: { lat: number; lng: number }) {
  return geohashForLocation([p.lat, p.lng]);
}

export async function expectCode(p: Promise<unknown>, code: string): Promise<void> {
  try {
    await p;
  } catch (e) {
    const got = String((e as { code?: string }).code ?? e);
    if (!got.includes(code)) throw new Error(`expected ${code}, got ${got}: ${(e as Error).message}`);
    return;
  }
  throw new Error(`expected ${code} but call succeeded`);
}
