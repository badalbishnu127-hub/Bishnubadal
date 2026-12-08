import { AmbulanceType, RequestedAmbulanceType } from './types';

export interface Tariff {
  baseFare: number; // NPR, covers the first `includedKm`
  includedKm: number;
  perKm: number; // NPR per km beyond includedKm
  minimumFare: number;
}

export type TariffTable = Record<AmbulanceType, Tariff>;

/**
 * Default tariffs (NPR). These are placeholders that the operator must review
 * against local regulations and partner agreements. Administrators override
 * them at runtime in Firestore `config/tariffs` (see admin dashboard).
 */
export const DEFAULT_TARIFFS: TariffTable = {
  basic: { baseFare: 500, includedKm: 3, perKm: 40, minimumFare: 500 },
  advanced: { baseFare: 1000, includedKm: 3, perKm: 60, minimumFare: 1000 },
  icu: { baseFare: 2500, includedKm: 3, perKm: 100, minimumFare: 2500 },
  neonatal: { baseFare: 2500, includedKm: 3, perKm: 100, minimumFare: 2500 },
  mortuary: { baseFare: 800, includedKm: 3, perKm: 45, minimumFare: 800 },
};

export interface FareEstimate {
  currency: 'NPR';
  amount: number;
  low: number;
  high: number;
  distanceKm: number;
  tariffType: AmbulanceType;
  approximate: boolean;
}

export function mergeTariffs(overrides: unknown): TariffTable {
  const result: TariffTable = { ...DEFAULT_TARIFFS };
  if (!overrides || typeof overrides !== 'object') return result;
  for (const key of Object.keys(DEFAULT_TARIFFS) as AmbulanceType[]) {
    const o = (overrides as Record<string, unknown>)[key];
    if (!o || typeof o !== 'object') continue;
    const t = o as Record<string, unknown>;
    const pick = (k: keyof Tariff) =>
      typeof t[k] === 'number' && Number.isFinite(t[k]) && (t[k] as number) >= 0
        ? (t[k] as number)
        : DEFAULT_TARIFFS[key][k];
    result[key] = {
      baseFare: pick('baseFare'),
      includedKm: pick('includedKm'),
      perKm: pick('perKm'),
      minimumFare: pick('minimumFare'),
    };
  }
  return result;
}

/** Rounds to the nearest 10 NPR as cash is typically handled that way. */
function roundNpr(n: number): number {
  return Math.round(n / 10) * 10;
}

export function estimateFare(
  distanceKm: number,
  requested: RequestedAmbulanceType,
  tariffs: TariffTable = DEFAULT_TARIFFS,
  approximate = true,
): FareEstimate {
  const type: AmbulanceType = requested === 'any' ? 'basic' : requested;
  const t = tariffs[type];
  const km = Math.max(0, distanceKm);
  const raw = t.baseFare + Math.max(0, km - t.includedKm) * t.perKm;
  const amount = roundNpr(Math.max(t.minimumFare, raw));
  // Approximate distances get a wider band.
  const spread = approximate ? 0.2 : 0.1;
  return {
    currency: 'NPR',
    amount,
    low: roundNpr(Math.max(t.minimumFare, amount * (1 - spread))),
    high: roundNpr(amount * (1 + spread)),
    distanceKm: Math.round(km * 10) / 10,
    tariffType: type,
    approximate,
  };
}
