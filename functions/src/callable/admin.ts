import { HttpsError } from 'firebase-functions/v2/https';
import { AggregateField } from 'firebase-admin/firestore';
import { ACTIVE_STATUSES } from '../domain/types';
import * as v from '../domain/validation';
import { audit } from '../lib/audit';
import { callable, requireCtx } from '../lib/callable';
import { auth, col, db, FieldValue, Timestamp } from '../lib/firebase';
import { messages } from '../lib/messages';
import { notifyUsers } from '../lib/notify';
import { releasePatient } from '../services/dispatch';

const adminOnly = { requireAdmin: true, requirePhone: false } as const;

/** Approve or reject a driver's verification documents. */
export const adminReviewDriver = callable<unknown, unknown>(
  'adminReviewDriver',
  async (raw, c) => {
    const ctx = requireCtx(c);
    const data = v.asObject(raw, 'request');
    const driverId = v.id(data.driverId, 'driverId');
    const decision = data.decision;
    if (decision !== 'approve' && decision !== 'reject') throw new v.ValidationError('decision must be approve or reject');
    const reason = v.str(data.reason, 'reason', { max: 500, optional: decision === 'approve' });
    const driverRef = col.drivers().doc(driverId);

    await db.runTransaction(async (tx) => {
      const d = await tx.get(driverRef);
      if (!d.exists) throw new HttpsError('not-found', 'Driver not found.');
      if (!['pending', 'approved', 'rejected'].includes(d.get('verificationStatus'))) {
        throw new HttpsError('failed-precondition', 'Driver has not submitted documents.');
      }
      const locRef = col.driverLocations().doc(driverId);
      const loc = await tx.get(locRef);
      const now = Timestamp.now();
      tx.update(driverRef, {
        verificationStatus: decision === 'approve' ? 'approved' : 'rejected',
        rejectionReason: decision === 'approve' ? null : reason,
        reviewedAt: now,
        reviewedBy: ctx.uid,
        ...(decision === 'reject' ? { isOnline: false } : {}),
      });
      if (decision === 'reject' && loc.exists && !loc.get('bookingId')) {
        tx.update(locRef, { online: false, available: false, verified: false });
      }
      audit(
        { action: 'driver.reviewed', actorId: ctx.uid, actorRole: 'admin', targetId: driverId, details: { decision, reason } },
        tx,
      );
    });
    await notifyUsers([driverId], {
      type: 'verification',
      priority: 'high',
      ...messages.driverReviewed(decision === 'approve', reason),
    });
    return { ok: true };
  },
  adminOnly,
);

/** Suspend / reinstate a user. Disables Firebase Auth sign-in and revokes sessions. */
export const adminSetUserSuspended = callable<unknown, unknown>(
  'adminSetUserSuspended',
  async (raw, c) => {
    const ctx = requireCtx(c);
    const data = v.asObject(raw, 'request');
    const uid = v.id(data.uid, 'uid');
    const suspended = v.bool(data.suspended, 'suspended');
    const reason = v.str(data.reason, 'reason', { max: 500, optional: !suspended });
    if (uid === ctx.uid) throw new HttpsError('failed-precondition', 'You cannot suspend your own account.');

    const target = await auth.getUser(uid).catch(() => null);
    if (!target) throw new HttpsError('not-found', 'User not found.');
    if (target.customClaims?.admin === true) throw new HttpsError('permission-denied', 'Administrators cannot be suspended here.');

    if (suspended) {
      // Do not strand a patient mid-trip without a record: block if driver is on an active trip.
      const loc = await col.driverLocations().doc(uid).get();
      if (loc.exists && loc.get('bookingId')) {
        throw new HttpsError('failed-precondition', 'Driver is on an active trip. Reassign or complete it first.');
      }
    }

    await col.users().doc(uid).set(
      { suspended, suspendedReason: suspended ? reason : null, suspendedAt: suspended ? Timestamp.now() : null },
      { merge: true },
    );
    const driverSnap = await col.drivers().doc(uid).get();
    if (driverSnap.exists && suspended) {
      await driverSnap.ref.update({ isOnline: false });
      const loc = col.driverLocations().doc(uid);
      if ((await loc.get()).exists) await loc.update({ online: false, available: false });
    }
    if (suspended) {
      await notifyUsers([uid], { type: 'account', priority: 'normal', ...messages.accountSuspended() });
    }
    await auth.updateUser(uid, { disabled: suspended });
    if (suspended) await auth.revokeRefreshTokens(uid);
    await audit({
      action: suspended ? 'user.suspended' : 'user.unsuspended',
      actorId: ctx.uid,
      actorRole: 'admin',
      targetId: uid,
      details: { reason },
    });
    return { ok: true };
  },
  adminOnly,
);

/** Manually assign a searching booking to a specific verified, available driver. */
export const adminAssignDriver = callable<unknown, unknown>(
  'adminAssignDriver',
  async (raw, c) => {
    const ctx = requireCtx(c);
    const data = v.asObject(raw, 'request');
    const bookingId = v.id(data.bookingId, 'bookingId');
    const driverId = v.id(data.driverId, 'driverId');
    const ref = col.bookings().doc(bookingId);
    await db.runTransaction(async (tx) => {
      const [b, d, loc] = await Promise.all([
        tx.get(ref),
        tx.get(col.drivers().doc(driverId)),
        tx.get(col.driverLocations().doc(driverId)),
      ]);
      if (!b.exists) throw new HttpsError('not-found', 'Booking not found.');
      if (b.get('status') !== 'searching') throw new HttpsError('failed-precondition', 'Booking is not searching.');
      if (!d.exists || d.get('verificationStatus') !== 'approved') throw new HttpsError('failed-precondition', 'Driver is not verified.');
      if (!loc.exists || loc.get('online') !== true || loc.get('bookingId')) {
        throw new HttpsError('failed-precondition', 'Driver is not online and free.');
      }
      const kind = loc.get('vehicleKind') ?? 'ambulance';
      const wanted = (b.get('service') ?? 'ambulance') === 'ambulance' ? 'ambulance' : b.get('rideVehicle');
      if (kind !== wanted) throw new HttpsError('failed-precondition', `This request needs a ${wanted} driver.`);
      const now = Timestamp.now();
      tx.update(ref, {
        status: 'driver_assigned',
        driverId,
        offeredDriverIds: [driverId],
        assignedAt: now,
        assignedBy: ctx.uid,
        offerExpiresAt: null,
        updatedAt: now,
        statusHistory: FieldValue.arrayUnion({ status: 'driver_assigned', at: now, by: ctx.uid }),
      });
      audit({ action: 'booking.admin_assigned', actorId: ctx.uid, actorRole: 'admin', bookingId, targetId: driverId }, tx);
    });
    await notifyUsers([driverId], { type: 'booking_offer', bookingId, priority: 'emergency', ...messages.adminAssigned() });
    return { ok: true };
  },
  adminOnly,
);

/** Admin cancels any active booking (e.g. fraudulent or duplicate). */
export const adminCancelBooking = callable<unknown, unknown>(
  'adminCancelBooking',
  async (raw, c) => {
    const ctx = requireCtx(c);
    const data = v.asObject(raw, 'request');
    const bookingId = v.id(data.bookingId, 'bookingId');
    const note = v.str(data.note, 'note', { max: 500, optional: true }) ?? '';
    const ref = col.bookings().doc(bookingId);
    const out = await db.runTransaction(async (tx) => {
      const b = await tx.get(ref);
      if (!b.exists) throw new HttpsError('not-found', 'Booking not found.');
      if (!ACTIVE_STATUSES.includes(b.get('status'))) throw new HttpsError('failed-precondition', 'Booking is not active.');
      const driverId: string | null = b.get('driverId');
      const loc = driverId ? await tx.get(col.driverLocations().doc(driverId)) : null;
      await releasePatient(tx, b.get('patientId'), bookingId);
      const now = Timestamp.now();
      tx.update(ref, {
        status: 'cancelled',
        cancelReason: 'admin_cancelled',
        cancelledBy: 'admin',
        adminNote: note,
        cancelledAt: now,
        offeredDriverIds: [],
        offerExpiresAt: null,
        updatedAt: now,
        statusHistory: FieldValue.arrayUnion({ status: 'cancelled', at: now, by: ctx.uid }),
      });
      if (loc?.exists && loc.get('bookingId') === bookingId) {
        tx.update(loc.ref, { bookingId: null, available: loc.get('online') === true });
      }
      audit({ action: 'booking.cancelled', actorId: ctx.uid, actorRole: 'admin', bookingId, details: { note } }, tx);
      return { patientId: b.get('patientId') as string, driverId };
    });
    const msg = {
      title: { en: 'Booking cancelled by AMBULINK', ne: 'AMBULINK द्वारा बुकिङ रद्द' },
      body: { en: 'This booking was cancelled by support.', ne: 'यो बुकिङ सहयोग टोलीले रद्द गर्‍यो।' },
    };
    await notifyUsers([out.patientId, ...(out.driverId ? [out.driverId] : [])], {
      type: 'booking_cancelled',
      bookingId,
      priority: 'high',
      ...msg,
    });
    return { ok: true };
  },
  adminOnly,
);

/** Dashboard counters computed with aggregation queries. */
export const adminGetStats = callable<unknown, unknown>(
  'adminGetStats',
  async () => {
    const count = async (q: FirebaseFirestore.Query) => (await q.count().get()).data().count;
    const since = Timestamp.fromMillis(Date.now() - 24 * 3600_000);
    const [
      users,
      patients,
      drivers,
      pendingDrivers,
      approvedDrivers,
      onlineDrivers,
      activeBookings,
      criticalActive,
      bookings24h,
      completed,
      cancelled,
      openComplaints,
    ] = await Promise.all([
      count(col.users()),
      count(col.users().where('role', '==', 'patient')),
      count(col.drivers()),
      count(col.drivers().where('verificationStatus', '==', 'pending')),
      count(col.drivers().where('verificationStatus', '==', 'approved')),
      count(col.driverLocations().where('online', '==', true)),
      count(col.bookings().where('status', 'in', [...ACTIVE_STATUSES])),
      count(col.bookings().where('status', 'in', [...ACTIVE_STATUSES]).where('condition', '==', 'critical')),
      count(col.bookings().where('createdAt', '>=', since)),
      count(col.bookings().where('status', '==', 'completed')),
      count(col.bookings().where('status', '==', 'cancelled')),
      count(col.complaints().where('status', 'in', ['open', 'in_review'])),
    ]);
    const cash = await col
      .payments()
      .where('status', '==', 'collected')
      .aggregate({ total: AggregateField.sum('amount') })
      .get();
    return {
      users,
      patients,
      drivers,
      pendingDrivers,
      approvedDrivers,
      onlineDrivers,
      activeBookings,
      criticalActive,
      bookings24h,
      completed,
      cancelled,
      openComplaints,
      cashCollectedNpr: cash.data().total ?? 0,
      generatedAt: new Date().toISOString(),
    };
  },
  adminOnly,
);
