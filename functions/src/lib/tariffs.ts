import { mergeTariffs, TariffTable } from '../domain/fare';
import { col } from './firebase';

let cache: { at: number; table: TariffTable } | null = null;

/** Tariffs from Firestore `config/tariffs` (admin-editable) merged over defaults; cached 5 minutes. */
export async function loadTariffs(): Promise<TariffTable> {
  if (cache && Date.now() - cache.at < 5 * 60_000) return cache.table;
  const snap = await col.config().doc('tariffs').get();
  const table = mergeTariffs(snap.exists ? snap.data() : null);
  cache = { at: Date.now(), table };
  return table;
}
