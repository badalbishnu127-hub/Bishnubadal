import { useState } from 'react';
import { addDoc, collection, deleteDoc, doc, query, serverTimestamp, updateDoc } from 'firebase/firestore';
import { db } from '../firebase';
import { useQuery } from '../hooks';
import { ActionButton, Badge, Empty, ErrorBox, Field, Loading, Page } from '../ui';

const blank = { name: '', centerLat: '', centerLng: '', radiusKm: '15' };

export default function ServiceAreas() {
  const { docs, loading, error } = useQuery(() => query(collection(db, 'service_areas')), []);
  const [form, setForm] = useState(blank);
  const [formError, setFormError] = useState<string | null>(null);

  const add = async () => {
    const lat = Number(form.centerLat);
    const lng = Number(form.centerLng);
    const r = Number(form.radiusKm);
    if (!form.name.trim()) return setFormError('Name is required.');
    if (!Number.isFinite(lat) || lat < -90 || lat > 90 || !Number.isFinite(lng) || lng < -180 || lng > 180)
      return setFormError('Enter a valid latitude and longitude.');
    if (!(r > 0 && r <= 500)) return setFormError('Radius must be between 0 and 500 km.');
    setFormError(null);
    await addDoc(collection(db, 'service_areas'), {
      name: form.name.trim(),
      centerLat: lat,
      centerLng: lng,
      radiusKm: r,
      active: true,
      createdAt: serverTimestamp(),
    });
    setForm(blank);
  };

  const sorted = [...docs].sort((a, b) => String(a.name).localeCompare(String(b.name)));
  return (
    <Page title="Service areas">
      <p className="muted small">
        Areas drivers choose when registering and patients see as covered. They describe where you operate; dispatch
        itself always searches outward from the pickup point.
      </p>
      <ErrorBox error={error} />
      <div className="card">
        <h3>Add area</h3>
        <div className="form-row">
          <Field label="Name"><input value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} placeholder="Kathmandu Valley" /></Field>
          <Field label="Centre latitude"><input value={form.centerLat} onChange={(e) => setForm({ ...form, centerLat: e.target.value })} placeholder="27.7172" /></Field>
          <Field label="Centre longitude"><input value={form.centerLng} onChange={(e) => setForm({ ...form, centerLng: e.target.value })} placeholder="85.3240" /></Field>
          <Field label="Radius (km)"><input value={form.radiusKm} onChange={(e) => setForm({ ...form, radiusKm: e.target.value })} /></Field>
          <ActionButton onRun={add}>Add</ActionButton>
        </div>
        {formError && <div className="error">{formError}</div>}
      </div>
      {loading ? <Loading /> : sorted.length === 0 ? <Empty text="No service areas yet." /> : (
        <table>
          <thead><tr><th>Name</th><th>Centre</th><th>Radius</th><th>Status</th><th /></tr></thead>
          <tbody>
            {sorted.map((a) => (
              <tr key={a.id}>
                <td>{a.name}</td>
                <td>{Number(a.centerLat).toFixed(4)}, {Number(a.centerLng).toFixed(4)}</td>
                <td>{a.radiusKm} km</td>
                <td><Badge value={a.active ? 'active' : 'inactive'} tone={a.active ? 'green' : 'grey'} /></td>
                <td className="actions">
                  <ActionButton kind="secondary" onRun={() => updateDoc(doc(db, 'service_areas', a.id), { active: !a.active, updatedAt: serverTimestamp() })}>
                    {a.active ? 'Deactivate' : 'Activate'}
                  </ActionButton>
                  <ActionButton kind="danger" confirm={`Delete ${a.name}?`} onRun={() => deleteDoc(doc(db, 'service_areas', a.id))}>Delete</ActionButton>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </Page>
  );
}
