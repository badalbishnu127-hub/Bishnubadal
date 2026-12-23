import { mergeRideTariffs, mergeTariffs, Tariff, TariffTable } from '../domain/fare';
import { RideVehicle } from '../domain/types';
import { col } from './firebase';

let cache: { at: number; table: TariffTable; ride: Record<RideVehicle, Tariff> } | null = null;

async function load() {
  if (cache && Date.now() - cache.at < 5 * 60_000) return cache;
  const snap = await col.config().doc('tariffs').get();
  const data = snap.exists ? snap.data() : null;
  cache = { at: Date.now(), table: mergeTariffs(data), ride: mergeRideTariffs(data) };
  return cache;
}

/** Ambulance tariffs from Firestore `config/tariffs` (admin-editable) merged over defaults; cached 5 minutes. */
export async function loadTariffs(): Promise<TariffTable> {
  return (await load()).table;
}

/** Ride-sharing tariffs (`ride_bike`, `ride_car` in `config/tariffs`). */
export async function loadRideTariffs(): Promise<Record<RideVehicle, Tariff>> {
  return (await load()).ride;
}
