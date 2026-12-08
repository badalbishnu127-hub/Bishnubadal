import { logger } from 'firebase-functions';
import { CallableRequest, HttpsError, onCall } from 'firebase-functions/v2/https';
import { ValidationError } from '../domain/validation';
import { col, REGION } from './firebase';

export interface AuthedContext {
  uid: string;
  phone: string;
  isAdmin: boolean;
  token: Record<string, unknown>;
}

export interface CallableOpts {
  /** Require a verified phone number in the ID token (default true). */
  requirePhone?: boolean;
  /** Require the `admin` custom claim. */
  requireAdmin?: boolean;
  /** Allow unauthenticated callers (account recovery only). */
  allowAnonymous?: boolean;
  /** Reject suspended accounts (default true). */
  checkSuspended?: boolean;
}

/**
 * Wraps a callable with authentication, authorization, input-validation error
 * mapping and structured logging. Every business callable goes through here.
 */
export function callable<TIn, TOut>(
  name: string,
  handler: (data: TIn, ctx: AuthedContext | null, req: CallableRequest<TIn>) => Promise<TOut>,
  opts: CallableOpts = {},
) {
  const requirePhone = opts.requirePhone ?? true;
  const checkSuspended = opts.checkSuspended ?? true;
  return onCall<TIn>({ region: REGION, cors: true, maxInstances: 50 }, async (req) => {
    try {
      if (!req.auth) {
        if (opts.allowAnonymous) return await handler(req.data, null, req);
        throw new HttpsError('unauthenticated', 'Please sign in to continue.');
      }
      const token = req.auth.token as unknown as Record<string, unknown>;
      const phone = typeof token.phone_number === 'string' ? token.phone_number : '';
      const isAdmin = token.admin === true;
      if (opts.requireAdmin && !isAdmin) {
        throw new HttpsError('permission-denied', 'Administrator access required.');
      }
      if (requirePhone && !phone && !isAdmin) {
        throw new HttpsError('failed-precondition', 'A verified mobile number is required.');
      }
      if (checkSuspended && !isAdmin) {
        const u = await col.users().doc(req.auth.uid).get();
        if (u.exists && u.get('suspended') === true) {
          throw new HttpsError('permission-denied', 'This account is suspended. Please contact support.');
        }
      }
      return await handler(req.data, { uid: req.auth.uid, phone, isAdmin, token }, req);
    } catch (err) {
      if (err instanceof HttpsError) {
        if (err.code !== 'failed-precondition' && err.code !== 'invalid-argument') {
          logger.warn(`${name} rejected`, { code: err.code, message: err.message, uid: req.auth?.uid });
        }
        throw err;
      }
      if (err instanceof ValidationError) {
        throw new HttpsError('invalid-argument', err.message);
      }
      logger.error(`${name} failed`, { err: String(err), stack: (err as Error)?.stack, uid: req.auth?.uid });
      throw new HttpsError('internal', 'Something went wrong. Please try again.');
    }
  });
}

export function requireCtx(ctx: AuthedContext | null): AuthedContext {
  if (!ctx) throw new HttpsError('unauthenticated', 'Please sign in to continue.');
  return ctx;
}

export { HttpsError };
