import { logger } from 'firebase-functions';
import { Transaction } from 'firebase-admin/firestore';
import { col, FieldValue } from './firebase';

export type AuditAction =
  | 'booking.created'
  | 'user.mode_switched'
  | 'booking.critical_created'
  | 'booking.accepted'
  | 'booking.rejected'
  | 'booking.status_changed'
  | 'booking.cancelled'
  | 'booking.driver_withdrew'
  | 'booking.no_driver_available'
  | 'booking.admin_assigned'
  | 'payment.cash_collected'
  | 'driver.submitted_verification'
  | 'driver.reviewed'
  | 'driver.availability_changed'
  | 'user.suspended'
  | 'user.unsuspended'
  | 'account.recovery_requested'
  | 'account.deleted'
  | 'ride.created'
  | 'delivery.created';

export interface AuditEntry {
  action: AuditAction;
  actorId: string | null;
  actorRole: 'patient' | 'driver' | 'admin' | 'system' | 'anonymous';
  targetId?: string;
  bookingId?: string;
  details?: Record<string, unknown>;
}

/** Writes an immutable audit record. Inside a transaction when one is provided. */
export function audit(entry: AuditEntry, tx?: Transaction): void | Promise<void> {
  const ref = col.auditLogs().doc();
  const data = { ...entry, createdAt: FieldValue.serverTimestamp() };
  if (tx) {
    tx.set(ref, data);
    return;
  }
  return ref.set(data).then(
    () => undefined,
    (err) => logger.error('audit log write failed', { err: String(err), entry }),
  );
}
