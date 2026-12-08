/** Shared domain types and constants for AMBULINK. Mirrored in the Flutter app (lib/core/constants). */

export const BOOKING_STATUSES = [
  'searching',
  'driver_assigned',
  'accepted',
  'on_the_way',
  'arrived',
  'picked_up',
  'reached_hospital',
  'completed',
  'cancelled',
] as const;
export type BookingStatus = (typeof BOOKING_STATUSES)[number];

/** Statuses during which a booking is "live" (patient cannot create another). */
export const ACTIVE_STATUSES: readonly BookingStatus[] = [
  'searching',
  'driver_assigned',
  'accepted',
  'on_the_way',
  'arrived',
  'picked_up',
  'reached_hospital',
];

/** Statuses in which a driver is attached and travelling / serving. */
export const DRIVER_ENGAGED_STATUSES: readonly BookingStatus[] = [
  'accepted',
  'on_the_way',
  'arrived',
  'picked_up',
  'reached_hospital',
];

export const CONDITIONS = ['normal', 'medium', 'critical'] as const;
export type Condition = (typeof CONDITIONS)[number];

/** Lower number = higher dispatch priority. */
export const CONDITION_PRIORITY: Record<Condition, number> = {
  critical: 1,
  medium: 2,
  normal: 3,
};

export const AMBULANCE_TYPES = ['basic', 'advanced', 'icu', 'mortuary', 'neonatal'] as const;
export type AmbulanceType = (typeof AMBULANCE_TYPES)[number];
export type RequestedAmbulanceType = AmbulanceType | 'any';

export const DRIVER_VERIFICATION = ['unsubmitted', 'pending', 'approved', 'rejected', 'suspended'] as const;
export type DriverVerification = (typeof DRIVER_VERIFICATION)[number];

export interface LatLng {
  lat: number;
  lng: number;
}

export interface Place extends LatLng {
  address: string;
}

export const CANCEL_REASONS = [
  'changed_mind',
  'found_other_transport',
  'driver_too_far',
  'driver_not_responding',
  'wrong_location',
  'emergency_services_called',
  'no_driver_available',
  'admin_cancelled',
  'driver_unable_to_continue',
  'other',
] as const;
export type CancelReason = (typeof CANCEL_REASONS)[number];
