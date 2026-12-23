import { isValidLatLng } from './geo';
import {
  AMBULANCE_TYPES,
  BOOKING_STATUSES,
  BookingStatus,
  CANCEL_REASONS,
  CancelReason,
  CASE_TYPES,
  CaseType,
  MAX_INJURED,
  REQUESTER_RELATIONS,
  RequesterRelation,
  CONDITIONS,
  Condition,
  Place,
  RequestedAmbulanceType,
  PACKAGE_SIZES,
  PackageSize,
  DELIVERY_PAYERS,
  DeliveryPayer,
  RIDE_VEHICLES,
  RideVehicle,
  VEHICLE_KINDS,
  VehicleKind,
} from './types';

export class ValidationError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'ValidationError';
  }
}

function asObject(v: unknown, name: string): Record<string, unknown> {
  if (!v || typeof v !== 'object' || Array.isArray(v)) throw new ValidationError(`${name} must be an object`);
  return v as Record<string, unknown>;
}

export function str(v: unknown, name: string, opts: { min?: number; max: number; optional?: boolean }): string | undefined {
  if (v === undefined || v === null || v === '') {
    if (opts.optional) return undefined;
    throw new ValidationError(`${name} is required`);
  }
  if (typeof v !== 'string') throw new ValidationError(`${name} must be a string`);
  const s = v.trim();
  if (s.length < (opts.min ?? 1)) throw new ValidationError(`${name} is too short`);
  if (s.length > opts.max) throw new ValidationError(`${name} is too long`);
  return s;
}

export function requiredStr(v: unknown, name: string, max: number, min = 1): string {
  return str(v, name, { max, min }) as string;
}

export function place(v: unknown, name: string): Place {
  const o = asObject(v, name);
  if (!isValidLatLng(o)) throw new ValidationError(`${name} has invalid coordinates`);
  const address = str(o.address, `${name}.address`, { max: 300, optional: true }) ?? '';
  return { lat: o.lat as number, lng: o.lng as number, address };
}

export function optionalPlace(v: unknown, name: string): Place | null {
  if (v === undefined || v === null) return null;
  return place(v, name);
}

export function condition(v: unknown): Condition {
  if (typeof v !== 'string' || !(CONDITIONS as readonly string[]).includes(v)) {
    throw new ValidationError('condition must be normal, medium or critical');
  }
  return v as Condition;
}

/** Missing means a medical case (older app versions do not send it). */
export function caseType(v: unknown): CaseType {
  if (v === undefined || v === null) return 'medical';
  if (typeof v !== 'string' || !(CASE_TYPES as readonly string[]).includes(v)) {
    throw new ValidationError('caseType must be medical or accident');
  }
  return v as CaseType;
}

/** Missing means the requester is the patient. */
export function requesterRelation(v: unknown): RequesterRelation {
  if (v === undefined || v === null) return 'self';
  if (typeof v !== 'string' || !(REQUESTER_RELATIONS as readonly string[]).includes(v)) {
    throw new ValidationError('requesterRelation must be self, known or bystander');
  }
  return v as RequesterRelation;
}

/** Number of injured people; only meaningful for accidents (defaults to 1). */
export function injuredCount(v: unknown): number {
  if (v === undefined || v === null) return 1;
  if (typeof v !== 'number' || !Number.isInteger(v) || v < 1 || v > MAX_INJURED) {
    throw new ValidationError(`injuredCount must be a whole number from 1 to ${MAX_INJURED}`);
  }
  return v;
}

export function ambulanceType(v: unknown): RequestedAmbulanceType {
  if (v === undefined || v === null || v === 'any') return 'any';
  if (typeof v !== 'string' || !(AMBULANCE_TYPES as readonly string[]).includes(v)) {
    throw new ValidationError('Unknown ambulance type');
  }
  return v as RequestedAmbulanceType;
}

export function rideVehicle(v: unknown): RideVehicle {
  if (typeof v !== 'string' || !(RIDE_VEHICLES as readonly string[]).includes(v)) {
    throw new ValidationError('vehicle must be bike or car');
  }
  return v as RideVehicle;
}

export function packageSize(v: unknown): PackageSize {
  if (v === undefined || v === null) return 'small';
  if (typeof v !== 'string' || !(PACKAGE_SIZES as readonly string[]).includes(v)) {
    throw new ValidationError('packageSize must be small, medium or large');
  }
  return v as PackageSize;
}

export function deliveryPayer(v: unknown): DeliveryPayer {
  if (v === undefined || v === null) return 'sender';
  if (typeof v !== 'string' || !(DELIVERY_PAYERS as readonly string[]).includes(v)) {
    throw new ValidationError('payer must be sender or receiver');
  }
  return v as DeliveryPayer;
}

export function vehicleKind(v: unknown): VehicleKind {
  if (v === undefined || v === null) return 'ambulance';
  if (typeof v !== 'string' || !(VEHICLE_KINDS as readonly string[]).includes(v)) {
    throw new ValidationError('Unknown vehicle kind');
  }
  return v as VehicleKind;
}

export function bookingStatus(v: unknown): BookingStatus {
  if (typeof v !== 'string' || !(BOOKING_STATUSES as readonly string[]).includes(v)) {
    throw new ValidationError('Unknown booking status');
  }
  return v as BookingStatus;
}

export function cancelReason(v: unknown): CancelReason {
  if (v === undefined || v === null) return 'other';
  if (typeof v !== 'string' || !(CANCEL_REASONS as readonly string[]).includes(v)) {
    throw new ValidationError('Unknown cancel reason');
  }
  return v as CancelReason;
}

/** Nepal mobile numbers in E.164: +977 98XXXXXXXX / 97XXXXXXXX; other E.164 accepted for expansion. */
export function e164(v: unknown, name: string): string {
  const s = requiredStr(v, name, 16, 8).replace(/[\s-]/g, '');
  if (!/^\+[1-9][0-9]{7,14}$/.test(s)) throw new ValidationError(`${name} must be in international format, e.g. +9779812345678`);
  return s;
}

export function id(v: unknown, name: string): string {
  const s = requiredStr(v, name, 128);
  if (!/^[A-Za-z0-9_-]+$/.test(s)) throw new ValidationError(`${name} is invalid`);
  return s;
}

export function bool(v: unknown, name: string): boolean {
  if (typeof v !== 'boolean') throw new ValidationError(`${name} must be true or false`);
  return v;
}

export function rating(v: unknown): number {
  if (typeof v !== 'number' || !Number.isInteger(v) || v < 1 || v > 5) {
    throw new ValidationError('rating must be an integer from 1 to 5');
  }
  return v;
}

export function money(v: unknown, name: string): number {
  if (typeof v !== 'number' || !Number.isFinite(v) || v < 0 || v > 1_000_000) {
    throw new ValidationError(`${name} must be a valid amount`);
  }
  return Math.round(v * 100) / 100;
}

export { asObject };
