/**
 * One account can be used in Patient mode and in Driver mode. The mode is the
 * user's `role` field; it is only changed server-side (switchMode), so that a
 * person can never be in the middle of a booking on one side and switch away.
 */
export const APP_MODES = ['patient', 'driver'] as const;
export type AppMode = (typeof APP_MODES)[number];

export interface ModeSwitchState {
  /** Patient side: id of a booking the user requested that is still active. */
  patientActiveBookingId?: string | null;
  /** Driver side: id of the trip the user is driving right now. */
  driverTripBookingId?: string | null;
}

/** Returns a user-facing reason the switch is not allowed, or null when it is. */
export function modeSwitchBlocker(to: AppMode, s: ModeSwitchState): string | null {
  if (to === 'driver' && s.patientActiveBookingId) {
    return 'You have an active ambulance request. Finish or cancel it before switching to Driver mode.';
  }
  if (to === 'patient' && s.driverTripBookingId) {
    return 'You are on a trip. Complete it before switching to Patient mode.';
  }
  return null;
}

/** Returns a user-facing reason the account cannot be deleted right now, or null. */
export function accountDeletionBlocker(s: ModeSwitchState): string | null {
  if (s.patientActiveBookingId) return 'You have an active ambulance request. Finish or cancel it before deleting your account.';
  if (s.driverTripBookingId) return 'You are on a trip. Complete it before deleting your account.';
  return null;
}
