import { HttpsError } from 'firebase-functions/v2/https';
import * as v from '../domain/validation';
import { audit } from '../lib/audit';
import { callable } from '../lib/callable';
import { col, db, Timestamp } from '../lib/firebase';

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
