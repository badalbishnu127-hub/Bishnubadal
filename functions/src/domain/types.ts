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

/** What happened: a medical problem (illness etc.) or an accident / injury. */
export const CASE_TYPES = ['medical', 'accident'] as const;
export type CaseType = (typeof CASE_TYPES)[number];

/**
 * Who is asking for the ambulance, relative to the patient:
 *  - self: the requester is the patient
 *  - known: family member / friend
 *  - bystander: a stranger at the scene (e.g. someone who saw a road accident)
 */
export const REQUESTER_RELATIONS = ['self', 'known', 'bystander'] as const;
export type RequesterRelation = (typeof REQUESTER_RELATIONS)[number];

export const MAX_INJURED = 20;

/** Driving experience ranges a driver picks during registration. */
export const DRIVING_EXPERIENCE = ['lt1', '1-2', '3-5', '6-10', '10+'] as const;

/** True when a stored expiry/renewal date is still in the future. */
export function isStillValid(date: { toMillis(): number } | Date | null | undefined, now = Date.now()): boolean {
  if (!date) return false;
  const ms = date instanceof Date ? date.getTime() : date.toMillis();
  return ms > now;
}

/**
 * Dispatch priority (lower = sooner). Accidents of the same condition are
 * served just ahead of medical cases, without jumping a more severe condition.
 */
export function bookingPriority(condition: Condition, caseType: CaseType): number {
  return CONDITION_PRIORITY[condition] - (caseType === 'accident' ? 0.5 : 0);
}

/** The two services offered after login: ambulance (emergency) and ride sharing. */
export const SERVICES = ['ambulance', 'ride', 'delivery'] as const;
export type Service = (typeof SERVICES)[number];

/** Ride-sharing vehicles: bike taxi and car taxi. */
export const RIDE_VEHICLES = ['bike', 'car'] as const;
export type RideVehicle = (typeof RIDE_VEHICLES)[number];

/** What a driver drives. Ambulance drivers never get ride requests and vice versa. */
export const VEHICLE_KINDS = ['ambulance', 'bike', 'car'] as const;
export type VehicleKind = (typeof VEHICLE_KINDS)[number];

/** Seats a passenger can book per ride vehicle. */
export const RIDE_SEATS: Record<RideVehicle, number> = { bike: 1, car: 4 };

/** Rides are always dispatched after every ambulance request (lower number = sooner). */
export const RIDE_PRIORITY = 10;
/** Parcel deliveries come after passengers. */
export const DELIVERY_PRIORITY = 11;

/** Parcel delivery by bike or car. A bike carries small and medium parcels only. */
export const PACKAGE_SIZES = ['small', 'medium', 'large'] as const;
export type PackageSize = (typeof PACKAGE_SIZES)[number];
export const BIKE_PACKAGE_SIZES: readonly PackageSize[] = ['small', 'medium'];

/** Who pays the delivery fare in cash: the sender at pickup or the receiver at drop. */
export const DELIVERY_PAYERS = ['sender', 'receiver'] as const;
export type DeliveryPayer = (typeof DELIVERY_PAYERS)[number];

/** Ride and delivery both use the bike / car fleet. */
export function usesFleet(service: Service): boolean {
  return service !== 'ambulance';
}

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
