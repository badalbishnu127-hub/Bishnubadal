import { getApps, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { FieldValue, getFirestore, Timestamp } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { getStorage } from 'firebase-admin/storage';

if (getApps().length === 0) initializeApp();

export const db = getFirestore();
// Optional fields (e.g. an omitted reason) are dropped instead of failing the write.
db.settings({ ignoreUndefinedProperties: true });
export const auth = getAuth();
export const messaging = getMessaging();
export const storage = () => getStorage().bucket();
export { FieldValue, Timestamp };

/** Region closest to Nepal that supports all products used. */
export const REGION = 'asia-south1';

export const col = {
  users: () => db.collection('users'),
  patients: () => db.collection('patients'),
  drivers: () => db.collection('drivers'),
  ambulances: () => db.collection('ambulances'),
  driverLocations: () => db.collection('driver_locations'),
  bookings: () => db.collection('bookings'),
  notifications: () => db.collection('notifications'),
  ratings: () => db.collection('ratings'),
  payments: () => db.collection('payments'),
  auditLogs: () => db.collection('audit_logs'),
  complaints: () => db.collection('complaints'),
  config: () => db.collection('config'),
  recoveryRequests: () => db.collection('recovery_requests'),
  stats: () => db.collection('stats'),
};

export function toMillis(v: unknown): number {
  if (v instanceof Timestamp) return v.toMillis();
  if (v instanceof Date) return v.getTime();
  if (typeof v === 'number') return v;
  return 0;
}
