import { ACTIVE_STATUSES, BookingStatus } from './types';

/** Ordered trip progression a driver walks through after accepting. */
export const DRIVER_TRIP_FLOW: readonly BookingStatus[] = [
  'accepted',
  'on_the_way',
  'arrived',
  'picked_up',
  'reached_hospital',
  'completed',
];

/**
 * Returns true when a driver may move a booking from `from` to `to`.
 * Drivers advance one step at a time. `reached_hospital` may be skipped
 * (e.g. inter-facility drop that is not a hospital) by going from
 * `picked_up` straight to `completed`.
 */
export function canDriverTransition(from: BookingStatus, to: BookingStatus): boolean {
  const i = DRIVER_TRIP_FLOW.indexOf(from);
  const j = DRIVER_TRIP_FLOW.indexOf(to);
  if (i < 0 || j < 0) return false;
  if (j === i + 1) return true;
  return from === 'picked_up' && to === 'completed';
}

/** A patient may cancel until the patient has been picked up. */
export function canPatientCancel(status: BookingStatus): boolean {
  return ['searching', 'driver_assigned', 'accepted', 'on_the_way', 'arrived'].includes(status);
}

/** A driver may withdraw from an accepted trip before pickup (booking returns to search). */
export function canDriverWithdraw(status: BookingStatus): boolean {
  return ['driver_assigned', 'accepted', 'on_the_way', 'arrived'].includes(status);
}

export function isActive(status: BookingStatus): boolean {
  return ACTIVE_STATUSES.includes(status);
}

/** Booking timestamp field recorded when entering a status. */
export function timestampFieldFor(status: BookingStatus): string {
  const map: Record<BookingStatus, string> = {
    searching: 'createdAt',
    driver_assigned: 'assignedAt',
    accepted: 'acceptedAt',
    on_the_way: 'onTheWayAt',
    arrived: 'arrivedAt',
    picked_up: 'pickedUpAt',
    reached_hospital: 'reachedHospitalAt',
    completed: 'completedAt',
    cancelled: 'cancelledAt',
  };
  return map[status];
}
