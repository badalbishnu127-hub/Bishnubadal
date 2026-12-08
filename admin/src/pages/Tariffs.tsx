import { useEffect, useState } from 'react';
import { doc, serverTimestamp, setDoc } from 'firebase/firestore';
import { auth, db } from '../firebase';
import { useDoc } from '../hooks';
import { ActionButton, ErrorBox, Loading, Page } from '../ui';
import { fmtDate } from '../util';

// Mirrors DEFAULT_TARIFFS in functions/src/domain/fare.ts (used when no override is saved).
const DEFAULTS: Record<string, Record<string, number>> = {
  basic: { baseFare: 500, includedKm: 3, perKm: 40, minimumFare: 500 },
  advanced: { baseFare: 1000, includedKm: 3, perKm: 60, minimumFare: 1000 },
  icu: { baseFare: 2500, includedKm: 3, perKm: 100, minimumFare: 2500 },
  neonatal: { baseFare: 2500, includedKm: 3, perKm: 100, minimumFare: 2500 },
  mortuary: { baseFare: 800, includedKm: 3, perKm: 45, minimumFare: 800 },
};
const FIELDS: [string, string][] = [
  ['baseFare', 'Base fare (NPR)'],
  ['includedKm', 'Included km'],
  ['perKm', 'Per extra km (NPR)'],
  ['minimumFare', 'Minimum fare (NPR)'],
];

export default function Tariffs() {
  const { doc: saved, loading, error } = useDoc(doc(db, 'config', 'tariffs'), []);
  const [table, setTable] = useState<Record<string, Record<string, string>>>({});
  const [formError, setFormError] = useState<string | null>(null);

  useEffect(() => {
    const t: Record<string, Record<string, string>> = {};
    for (const type of Object.keys(DEFAULTS)) {
      t[type] = {};
      for (const [f] of FIELDS) t[type][f] = String(saved?.[type]?.[f] ?? DEFAULTS[type][f]);
    }
    setTable(t);
  }, [saved]);

  const save = async () => {
    const out: Record<string, Record<string, number>> = {};
    for (const [type, row] of Object.entries(table)) {
      out[type] = {};
      for (const [f, v] of Object.entries(row)) {
        const n = Number(v);
        if (!Number.isFinite(n) || n < 0 || n > 1_000_000) return setFormError(`Invalid ${f} for ${type}.`);
        out[type][f] = n;
      }
    }
    setFormError(null);
    await setDoc(doc(db, 'config', 'tariffs'), { ...out, updatedAt: serverTimestamp(), updatedBy: auth.currentUser?.uid ?? null });
  };

  if (loading) return <Loading />;
  return (
    <Page title="Fare tariffs" actions={<ActionButton onRun={save} confirm="Save tariffs? New estimates use them within ~5 minutes.">Save</ActionButton>}>
      <p className="muted small">
        Used for the approximate fare shown to patients before booking. Final cash amounts are agreed and recorded by the
        driver. {saved ? `Last saved ${fmtDate(saved.updatedAt)}.` : 'Currently using built-in defaults.'}
      </p>
      <ErrorBox error={error || formError} />
      <table>
        <thead><tr><th>Ambulance type</th>{FIELDS.map(([f, l]) => <th key={f}>{l}</th>)}</tr></thead>
        <tbody>
          {Object.keys(DEFAULTS).map((type) => (
            <tr key={type}>
              <td>{type}</td>
              {FIELDS.map(([f]) => (
                <td key={f}>
                  <input className="num" inputMode="decimal" value={table[type]?.[f] ?? ''}
                    onChange={(e) => setTable({ ...table, [type]: { ...table[type], [f]: e.target.value } })} />
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </Page>
  );
}
