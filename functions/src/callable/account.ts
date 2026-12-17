import { HttpsError } from 'firebase-functions/v2/https';
import * as v from '../domain/validation';
import { audit } from '../lib/audit';
import { callable, requireCtx } from '../lib/callable';
import { accountDeletionBlocker, APP_MODES, AppMode, modeSwitchBlocker } from '../domain/mode';
import { auth, col, db, storage, Timestamp } from '../lib/firebase';

/**
 * Account recovery request for users who lost access to both their phone
 * number and Google account. Callable without sign-in; rate limited per phone.
 * Support staff verify identity out-of-band before acting in the admin dashboard.
 */
export const requestAccountRecovery = callable<unknown, unknown>(
  'requestAccountRecovery',
  async (raw, ctx) => {
    const data = v.asObject(raw, 'request');
    const registeredPhone = v.e164(data.registeredPhone, 'registeredPhone');
    const contactPhone = v.e164(data.contactPhone, 'contactPhone');
    const fullName = v.requiredStr(data.fullName, 'fullName', 80, 2);
    const email = v.str(data.email, 'email', { max: 120, optional: true });
    if (email && !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) throw new v.ValidationError('email is invalid');
    const details = v.str(data.details, 'details', { max: 1000, optional: true }) ?? '';

    const key = registeredPhone.replace('+', '');
    const limiterRef = col.recoveryRequests().doc(`limit_${key}`);
    const reqRef = col.recoveryRequests().doc();
    await db.runTransaction(async (tx) => {
      const lim = await tx.get(limiterRef);
      const now = Date.now();
      const windowStart = lim.exists ? (lim.get('windowStart') as number) : 0;
      const n = lim.exists && now - windowStart < 24 * 3600_000 ? (lim.get('count') as number) : 0;
      if (n >= 3) throw new HttpsError('resource-exhausted', 'Too many recovery requests. Please try again tomorrow.');
      tx.set(limiterRef, { kind: 'limiter', windowStart: n === 0 ? now : windowStart, count: n + 1 });
      tx.set(reqRef, {
        kind: 'request',
        registeredPhone,
        contactPhone,
        fullName,
        email: email ?? null,
        details,
        requesterUid: ctx?.uid ?? null,
        status: 'open',
        createdAt: Timestamp.now(),
      });
      audit({ action: 'account.recovery_requested', actorId: ctx?.uid ?? null, actorRole: 'anonymous', targetId: reqRef.id }, tx);
    });
    return { ok: true, reference: reqRef.id.slice(0, 8).toUpperCase() };
  },
  { allowAnonymous: true, requirePhone: false, checkSuspended: false },
);

/**
 * Switches the signed-in user between Patient mode and Driver mode (same
 * account, same phone number). Going to Patient mode takes the driver offline.
 * Driver mode still requires an approved driver profile to receive requests.
 */
export const switchMode = callable<unknown, unknown>('switchMode', async (raw, c) => {
  const ctx = requireCtx(c);
  const data = v.asObject(raw, 'request');
  const to = data.mode;
  if (typeof to !== 'string' || !(APP_MODES as readonly string[]).includes(to)) {
    throw new v.ValidationError('mode must be patient or driver');
  }
  const mode = to as AppMode;
  const userRef = col.users().doc(ctx.uid);
  const locRef = col.driverLocations().doc(ctx.uid);
  const driverRef = col.drivers().doc(ctx.uid);
  const patientRef = col.patients().doc(ctx.uid);

  const from = await db.runTransaction(async (tx) => {
    const [user, loc, patient, driver] = await Promise.all([tx.get(userRef), tx.get(locRef), tx.get(patientRef), tx.get(driverRef)]);
    if (!user.exists) throw new HttpsError('failed-precondition', 'Complete sign-up first.');
    if (user.get('suspended') === true) throw new HttpsError('permission-denied', 'Your account is suspended.');
    const current = user.get('role') ?? null;
    if (current === mode) return current;
    const blocker = modeSwitchBlocker(mode, {
      patientActiveBookingId: patient.exists ? patient.get('activeBookingId') ?? null : null,
      driverTripBookingId: loc.exists ? loc.get('bookingId') ?? null : null,
    });
    if (blocker) throw new HttpsError('failed-precondition', blocker);
    const now = Timestamp.now();
    if (mode === 'driver' && !driver.exists) {
      // First time in Driver mode: start an empty registration (documents come next).
      tx.set(driverRef, {
        uid: ctx.uid,
        fullName: user.get('displayName') ?? '',
        phone: ctx.phone,
        verificationStatus: 'unsubmitted',
        createdAt: now,
        updatedAt: now,
      });
    }
    if (mode === 'patient' && !patient.exists) {
      tx.set(patientRef, { createdAt: now, updatedAt: now });
    }
    if (mode === 'patient') {
      // Leaving Driver mode: stop receiving requests.
      if (loc.exists) tx.update(locRef, { online: false, available: false, updatedAt: Timestamp.now() });
      if (driver.exists) tx.update(driverRef, { isOnline: false });
    }
    tx.update(userRef, { role: mode, updatedAt: Timestamp.now() });
    return current;
  });
  if (from !== mode) {
    await audit({ action: 'user.mode_switched', actorId: ctx.uid, actorRole: mode, details: { from, to: mode } });
  }
  return { mode };
});

/**
 * Deletes the signed-in user's account (Google Play requires in-app deletion).
 * Profile, driver data, documents, contacts and notifications are removed.
 * Past bookings stay for safety and legal records, with the person's name and
 * phone number removed. Refused while a request or trip is still active.
 */
export const deleteAccount = callable<unknown, unknown>(
  'deleteAccount',
  async (_raw, c) => {
    const ctx = requireCtx(c);
    const uid = ctx.uid;
    const userRef = col.users().doc(uid);
    const locRef = col.driverLocations().doc(uid);
    const patientRef = col.patients().doc(uid);

    await db.runTransaction(async (tx) => {
      const [loc, patient] = await Promise.all([tx.get(locRef), tx.get(patientRef)]);
      const blocker = accountDeletionBlocker({
        patientActiveBookingId: patient.exists ? patient.get('activeBookingId') ?? null : null,
        driverTripBookingId: loc.exists ? loc.get('bookingId') ?? null : null,
      });
      if (blocker) throw new HttpsError('failed-precondition', blocker);
      // Go offline at once so no new request can be offered while deleting.
      if (loc.exists) tx.update(locRef, { online: false, available: false, updatedAt: Timestamp.now() });
    });

    const role = (await userRef.get()).get('role') ?? 'patient';

    // Past bookings: keep the record, drop personal details.
    const asPatient = await col.bookings().where('patientId', '==', uid).get();
    for (let i = 0; i < asPatient.docs.length; i += 400) {
      const batch = db.batch();
      for (const d of asPatient.docs.slice(i, i + 400)) {
        batch.update(d.ref, {
          patientName: 'Deleted user',
          patientPhone: null,
          requesterName: null,
          requesterPhone: null,
          accountDeleted: true,
        });
      }
      await batch.commit();
    }

    const notes = await col.notifications().where('userId', '==', uid).get();
    for (let i = 0; i < notes.docs.length; i += 400) {
      const batch = db.batch();
      for (const d of notes.docs.slice(i, i + 400)) batch.delete(d.ref);
      await batch.commit();
    }

    await db.recursiveDelete(userRef); // includes emergency_contacts
    await Promise.all([
      patientRef.delete(),
      col.drivers().doc(uid).delete(),
      col.ambulances().doc(uid).delete(),
      locRef.delete(),
    ]);

    await Promise.all(
      [`driver_documents/${uid}/`, `profile_photos/${uid}/`].map((prefix) =>
        storage().deleteFiles({ prefix }).catch(() => undefined),
      ),
    );

    await audit({
      action: 'account.deleted',
      actorId: uid,
      actorRole: role === 'driver' ? 'driver' : 'patient',
      targetId: uid,
      details: { bookingsAnonymized: asPatient.size, notificationsDeleted: notes.size },
    });
    await auth.deleteUser(uid);
    return { ok: true };
  },
  { checkSuspended: false, requirePhone: false },
);
