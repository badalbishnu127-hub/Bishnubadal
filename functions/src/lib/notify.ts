import { logger } from 'firebase-functions';
import { MulticastMessage } from 'firebase-admin/messaging';
import { col, db, FieldValue, messaging } from './firebase';
import { Lang, LocalizedText } from './messages';

export type NotificationType =
  | 'booking_offer'
  | 'booking_taken'
  | 'booking_update'
  | 'booking_cancelled'
  | 'verification'
  | 'account';

export interface NotifyPayload {
  type: NotificationType;
  title: LocalizedText;
  body: LocalizedText;
  bookingId?: string;
  /** `emergency` uses the high-importance Android channel and critical sound. */
  priority?: 'emergency' | 'high' | 'normal';
  data?: Record<string, string>;
  /** Write to the in-app inbox as well (default true). */
  inbox?: boolean;
}

const INVALID_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
  'messaging/invalid-argument',
]);

/**
 * Sends a notification to each user (in their language) via FCM and stores it
 * in the in-app inbox. Never throws: push delivery is best-effort, and the app
 * also observes Firestore in real time so a lost push does not lose a request.
 */
export async function notifyUsers(userIds: string[], payload: NotifyPayload): Promise<void> {
  const ids = [...new Set(userIds.filter(Boolean))];
  if (ids.length === 0) return;
  try {
    const snaps = await db.getAll(...ids.map((id) => col.users().doc(id)));
    const batch = db.batch();
    const sends: Promise<void>[] = [];

    for (const snap of snaps) {
      const uid = snap.id;
      const lang: Lang = snap.get('language') === 'ne' ? 'ne' : 'en';
      const title = payload.title[lang];
      const body = payload.body[lang];

      if (payload.inbox !== false) {
        batch.set(col.notifications().doc(), {
          userId: uid,
          type: payload.type,
          title,
          body,
          bookingId: payload.bookingId ?? null,
          read: false,
          createdAt: FieldValue.serverTimestamp(),
        });
      }

      const tokens: string[] = Array.isArray(snap.get('fcmTokens')) ? snap.get('fcmTokens') : [];
      if (tokens.length === 0) continue;

      const emergency = payload.priority === 'emergency';
      const msg: MulticastMessage = {
        tokens,
        notification: { title, body },
        data: {
          type: payload.type,
          bookingId: payload.bookingId ?? '',
          priority: payload.priority ?? 'normal',
          ...(payload.data ?? {}),
        },
        android: {
          priority: payload.priority === 'normal' ? 'normal' : 'high',
          ttl: emergency ? 60_000 : 3_600_000,
          notification: {
            channelId: emergency ? 'ambulink_emergency' : 'ambulink_updates',
            priority: emergency ? 'max' : 'high',
            defaultSound: true,
          },
        },
        apns: {
          headers: {
            'apns-priority': payload.priority === 'normal' ? '5' : '10',
            ...(emergency ? { 'apns-expiration': String(Math.floor(Date.now() / 1000) + 60) } : {}),
          },
          payload: {
            aps: {
              sound: 'default',
              ...(emergency ? { 'interruption-level': 'time-sensitive' } : {}),
            },
          },
        },
      };

      sends.push(
        messaging
          .sendEachForMulticast(msg)
          .then(async (res) => {
            const invalid: string[] = [];
            res.responses.forEach((r, i) => {
              if (!r.success && r.error && INVALID_TOKEN_CODES.has(r.error.code)) invalid.push(tokens[i]);
            });
            if (invalid.length) {
              await col.users().doc(uid).update({ fcmTokens: FieldValue.arrayRemove(...invalid) });
            }
            if (res.failureCount > invalid.length) {
              logger.warn('Some push notifications failed', { uid, failures: res.failureCount });
            }
          })
          .catch((err) => logger.warn('FCM send failed', { uid, err: String(err) })),
      );
    }

    await Promise.all([batch.commit(), ...sends]);
  } catch (err) {
    logger.error('notifyUsers failed', { err: String(err), type: payload.type, ids });
  }
}
