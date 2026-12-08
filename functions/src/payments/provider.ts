/**
 * Payment provider abstraction.
 *
 * Only cash is enabled today: the driver records the amount received with the
 * `confirmCashPayment` callable, which writes `payments/{bookingId}`.
 *
 * To add eSewa, Khalti, Fonepay etc.:
 *  1. Implement `PaymentProvider` in this folder (e.g. `khalti.ts`).
 *     - `initiate` calls the gateway's server API with the merchant secret
 *       (stored with `firebase functions:secrets:set`, never in the app) and
 *       returns the redirect/pidx data the app opens.
 *     - `verify` calls the gateway's lookup/verification API server-side.
 *       A payment is marked `collected` ONLY after this server-side check.
 *  2. Register it in `PROVIDERS` below and expose `initiateOnlinePayment` /
 *     `verifyOnlinePayment` callables plus the gateway webhook (onRequest).
 *  3. Never trust a "success" redirect from the client on its own.
 */
export type PaymentMethod = 'cash' | 'esewa' | 'khalti';

export interface PaymentInitiation {
  provider: PaymentMethod;
  /** Data the client needs to continue (e.g. gateway URL / token). Empty for cash. */
  clientData: Record<string, string>;
}

export interface PaymentVerification {
  verified: boolean;
  amount: number;
  providerReference: string | null;
}

export interface PaymentProvider {
  readonly id: PaymentMethod;
  readonly enabled: boolean;
  initiate(bookingId: string, amountNpr: number): Promise<PaymentInitiation>;
  verify(bookingId: string, providerPayload: Record<string, unknown>): Promise<PaymentVerification>;
}

export const cashProvider: PaymentProvider = {
  id: 'cash',
  enabled: true,
  async initiate() {
    return { provider: 'cash', clientData: {} };
  },
  async verify() {
    // Cash is confirmed by the driver via confirmCashPayment, not by this method.
    throw new Error('Cash payments are confirmed by the driver.');
  },
};

export const PROVIDERS: Partial<Record<PaymentMethod, PaymentProvider>> = {
  cash: cashProvider,
};

export function enabledMethods(): PaymentMethod[] {
  return Object.values(PROVIDERS)
    .filter((p): p is PaymentProvider => !!p && p.enabled)
    .map((p) => p.id);
}
