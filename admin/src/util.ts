import { Timestamp } from 'firebase/firestore';

export type Doc = Record<string, any> & { id: string };

export function toDate(v: unknown): Date | null {
  if (v instanceof Timestamp) return v.toDate();
  if (typeof v === 'number') return new Date(v);
  if (v instanceof Date) return v;
  return null;
}

export function fmtDate(v: unknown): string {
  const d = toDate(v);
  return d ? d.toLocaleString('en-GB', { dateStyle: 'medium', timeStyle: 'short' }) : '—';
}

export function npr(v: unknown): string {
  return typeof v === 'number' ? `NPR ${v.toLocaleString('en-IN')}` : '—';
}

export function errMsg(e: unknown): string {
  if (e && typeof e === 'object' && 'message' in e) return String((e as { message: unknown }).message);
  return String(e);
}

export const label = (s: unknown) => (typeof s === 'string' ? s.replace(/_/g, ' ') : '—');

export const ACTIVE_STATUSES = [
  'searching',
  'driver_assigned',
  'accepted',
  'on_the_way',
  'arrived',
  'picked_up',
  'reached_hospital',
];
