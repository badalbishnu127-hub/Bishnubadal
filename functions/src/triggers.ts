import { logger } from 'firebase-functions';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { onTaskDispatched } from 'firebase-functions/v2/tasks';
import { col, REGION, Timestamp } from './lib/firebase';
import { enqueueTimeout, runDispatchRound } from './services/dispatch';

/** Fires when a dispatch round's offer window ends; moves to the next round if still unassigned. */
export const dispatchTimeout = onTaskDispatched<{ bookingId: string; round: number; attempt?: number }>(
  {
    region: REGION,
    retryConfig: { maxAttempts: 3, minBackoffSeconds: 5 },
    timeoutSeconds: 90,
    rateLimits: { maxConcurrentDispatches: 50 },
  },
  async (req) => {
    const { bookingId, round } = req.data;
    const attempt = req.data.attempt ?? 0;
    if (typeof bookingId !== 'string' || typeof round !== 'number') return;
    const res = await runDispatchRound(bookingId, { expectedRound: round, onlyIfExpired: true });
    if (typeof res === 'object') {
      // Delivered early (queues do not guarantee exact timing): wait out short
      // windows in-process, otherwise schedule again for the remaining time.
      const waitMs = res.notExpiredForMs;
      if (waitMs <= 30_000) {
        await new Promise((r) => setTimeout(r, waitMs + 250));
        await runDispatchRound(bookingId, { expectedRound: round, onlyIfExpired: true });
      } else if (attempt < 5) {
        await enqueueTimeout(bookingId, round, waitMs / 1000, attempt + 1);
      }
    }
  },
);

/**
 * Safety net for missed timeouts (e.g. task enqueue failure): every minute,
 * re-dispatch searching bookings whose offer window has passed, most critical first.
 */
export const dispatchSweeper = onSchedule(
  { region: REGION, schedule: 'every 1 minutes', timeZone: 'Asia/Kathmandu' },
  async () => {
    const snap = await col
      .bookings()
      .where('status', '==', 'searching')
      .where('offerExpiresAt', '<=', Timestamp.now())
      .orderBy('offerExpiresAt')
      .limit(200)
      .get();
    const docs = snap.docs.sort((a, b) => (a.get('priority') ?? 3) - (b.get('priority') ?? 3));
    for (const d of docs) {
      try {
        await runDispatchRound(d.id, { expectedRound: d.get('dispatchRound') ?? 0, onlyIfExpired: true });
      } catch (err) {
        logger.error('sweeper dispatch failed', { bookingId: d.id, err: String(err) });
      }
    }
  },
);

/** Marks drivers whose app stopped sending locations (crash, no network) as unavailable. */
export const staleDriverSweeper = onSchedule(
  { region: REGION, schedule: 'every 5 minutes', timeZone: 'Asia/Kathmandu' },
  async () => {
    const cutoff = Timestamp.fromMillis(Date.now() - 15 * 60_000);
    const snap = await col.driverLocations().where('available', '==', true).where('updatedAt', '<', cutoff).limit(500).get();
    await Promise.all(snap.docs.map((d) => d.ref.update({ available: false, online: false, staleSince: Timestamp.now() })));
    await Promise.all(snap.docs.map((d) => col.drivers().doc(d.id).update({ isOnline: false }).catch(() => undefined)));
    if (snap.size) logger.info('marked stale drivers offline', { count: snap.size });
  },
);
