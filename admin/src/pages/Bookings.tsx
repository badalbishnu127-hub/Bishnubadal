import { useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { collection, limit, orderBy, query, where } from 'firebase/firestore';
import { db } from '../firebase';
import { useQuery } from '../hooks';
import { Badge, Empty, ErrorBox, Loading, Page } from '../ui';
import { ACTIVE_STATUSES, fmtDate, label, toDate, type Doc } from '../util';

const RANK: Record<string, number> = { critical: 0, medium: 1, normal: 2 };

export function BookingTable({ docs }: { docs: Doc[] }) {
  return (
    <table>
      <thead>
        <tr>
          <th>Created</th>
          <th>Condition</th>
          <th>Status</th>
          <th>Patient</th>
          <th>Pickup</th>
          <th>Driver</th>
          <th>Type</th>
          <th />
        </tr>
      </thead>
      <tbody>
        {docs.map((b) => (
          <tr key={b.id} className={b.condition === 'critical' && ACTIVE_STATUSES.includes(b.status) ? 'row-critical' : ''}>
            <td>{fmtDate(b.createdAt)}</td>
            <td>
              {b.service === 'ride' || b.service === 'delivery' ? (
                <>
                  <Badge value={`${b.service}_${b.rideVehicle ?? 'bike'}`} />
                  <div className="muted small">
                    {b.service === 'delivery' ? `Delivery · ${b.packageSize ?? 'small'} parcel` : 'Ride'} · {b.rideVehicle === 'car' ? 'Car' : 'Bike'}
                  </div>
                </>
              ) : (
                <>
                  <Badge value={b.condition} />
                  <div className="muted small">
                    {b.caseType === 'accident' ? `Accident · ${b.injuredCount ?? 1} injured` : 'Medical'}
                  </div>
                </>
              )}
            </td>
            <td>
              <Badge value={b.status} />
              {b.cancelReason && <div className="muted small">{label(b.cancelReason)}</div>}
            </td>
            <td>
              {b.patientName || '—'}
              <div className="muted small">{b.patientPhone}</div>
              {b.requesterRelation && b.requesterRelation !== 'self' && (
                <div className="muted small">by {b.requesterRelation === 'bystander' ? 'bystander' : 'family/friend'}</div>
              )}
            </td>
            <td className="clip">{b.pickup?.address || '—'}</td>
            <td>{b.driver?.name || (b.status === 'searching' ? <span className="muted">round {b.dispatchRound ?? 0}</span> : '—')}</td>
            <td>{label(b.ambulanceType)}</td>
            <td><Link className="btn secondary small" to={`/booking/${b.id}`}>Open</Link></td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}

export default function Bookings() {
  const { view = 'active' } = useParams();
  const nav = useNavigate();
  const [condition, setCondition] = useState('all');
  const [lookup, setLookup] = useState('');

  const { docs, loading, error } = useQuery(() => {
    const c = collection(db, 'bookings');
    if (view === 'critical') return query(c, where('condition', '==', 'critical'), where('status', 'in', ACTIVE_STATUSES));
    if (view === 'active') return query(c, where('status', 'in', ACTIVE_STATUSES), limit(300));
    return condition === 'all'
      ? query(c, orderBy('createdAt', 'desc'), limit(150))
      : query(c, where('condition', '==', condition), orderBy('createdAt', 'desc'), limit(150));
  }, [view, condition]);

  const sorted =
    view === 'history'
      ? docs
      : [...docs].sort(
          (a, b) =>
            (RANK[a.condition] ?? 3) - (RANK[b.condition] ?? 3) ||
            (toDate(a.createdAt)?.getTime() ?? 0) - (toDate(b.createdAt)?.getTime() ?? 0),
        );

  const title = view === 'critical' ? 'Critical bookings (active)' : view === 'active' ? 'Active bookings' : 'Booking history';
  return (
    <Page
      title={title}
      actions={
        <>
          {view === 'history' && (
            <select value={condition} onChange={(e) => setCondition(e.target.value)}>
              <option value="all">All conditions</option>
              <option value="critical">Critical</option>
              <option value="medium">Medium</option>
              <option value="normal">Normal</option>
            </select>
          )}
          <form className="row" onSubmit={(e) => { e.preventDefault(); if (lookup.trim()) nav(`/booking/${lookup.trim()}`); }}>
            <input placeholder="Booking ID" value={lookup} onChange={(e) => setLookup(e.target.value)} />
            <button className="btn secondary">Open</button>
          </form>
        </>
      }
    >
      {view !== 'history' && <p className="muted small">Live: updates automatically. Critical bookings are listed first, oldest first.</p>}
      <ErrorBox error={error} />
      {loading ? <Loading /> : sorted.length === 0 ? <Empty text="No bookings." /> : <BookingTable docs={sorted} />}
    </Page>
  );
}
