import { Link, useParams } from 'react-router-dom';
import { collection, doc, query, where } from 'firebase/firestore';
import { call, db } from '../firebase';
import { useDoc, useQuery } from '../hooks';
import { ActionButton, Badge, Empty, ErrorBox, Loading, Page } from '../ui';
import { ACTIVE_STATUSES, fmtDate, label, npr, toDate, type Doc } from '../util';

function km(lat1: number, lng1: number, lat2: number, lng2: number) {
  const r = (d: number) => (d * Math.PI) / 180;
  const a = Math.sin(r(lat2 - lat1) / 2) ** 2 + Math.cos(r(lat1)) * Math.cos(r(lat2)) * Math.sin(r(lng2 - lng1) / 2) ** 2;
  return 2 * 6371 * Math.asin(Math.sqrt(a));
}

const mapLink = (lat?: number, lng?: number) =>
  typeof lat === 'number' && typeof lng === 'number' ? `https://www.google.com/maps?q=${lat},${lng}` : null;

export default function BookingDetail() {
  const { id = '' } = useParams();
  const booking = useDoc(doc(db, 'bookings', id), [id]);
  const b = booking.doc;
  const tracking = useDoc(doc(db, 'bookings', id, 'tracking', 'patient'), [id]);
  const driverLoc = useDoc(b?.driverId ? doc(db, 'driver_locations', b.driverId) : null, [b?.driverId]);
  const searching = b?.status === 'searching';
  const available = useQuery(
    () => (searching ? query(collection(db, 'driver_locations'), where('available', '==', true)) : null),
    [searching],
  );

  if (booking.loading) return <Loading />;
  if (!b) return <ErrorBox error={booking.error ?? 'Booking not found.'} />;
  const active = ACTIVE_STATUSES.includes(b.status);

  const candidates = available.docs
    .filter((d) => typeof d.lat === 'number' && typeof d.lng === 'number')
    .map((d): Doc & { dist: number } => ({ ...d, dist: km(b.pickup.lat, b.pickup.lng, d.lat, d.lng) }))
    .sort((x, y) => x.dist - y.dist)
    .slice(0, 15);

  const cancel = async () => {
    const note = window.prompt('Cancel this booking? Add a note for the audit log (the patient will be notified):');
    if (note === null) return;
    await call('adminCancelBooking', { bookingId: id, note });
  };

  const pickupLink = mapLink(b.pickup?.lat, b.pickup?.lng);
  const patientLink = mapLink(tracking.doc?.lat, tracking.doc?.lng);
  const driverLink = mapLink(driverLoc.doc?.lat, driverLoc.doc?.lng);

  return (
    <Page
      title={`Booking ${id.slice(0, 8).toUpperCase()}`}
      actions={active ? <ActionButton kind="danger" onRun={cancel}>Cancel booking</ActionButton> : null}
    >
      <ErrorBox error={booking.error} />
      {b.condition === 'critical' && active && <div className="banner red">CRITICAL — highest dispatch priority</div>}
      <div className="grid2">
        <div className="card">
          <h3>Request</h3>
          <dl>
            <dt>Status</dt><dd><Badge value={b.status} />{b.cancelReason && <> · {label(b.cancelReason)} ({b.cancelledBy})</>}</dd>
            <dt>Condition</dt><dd><Badge value={b.condition} /></dd>
            <dt>Case</dt>
            <dd>{b.caseType === 'accident' ? `Accident · ${b.injuredCount ?? 1} injured` : 'Medical'}</dd>
            <dt>Requested by</dt>
            <dd>
              {!b.requesterRelation || b.requesterRelation === 'self'
                ? 'Patient'
                : <>{b.requesterRelation === 'bystander' ? 'Bystander at the scene' : 'Family / friend'}
                    {b.requesterName ? ` · ${b.requesterName}` : ''}
                    {b.requesterPhone && <> · <a href={`tel:${b.requesterPhone}`}>{b.requesterPhone}</a></>}</>}
            </dd>
            <dt>Ambulance type</dt><dd>{label(b.ambulanceType)}</dd>
            <dt>Patient</dt><dd>{b.patientName} · <a href={`tel:${b.patientPhone}`}>{b.patientPhone}</a></dd>
            <dt>Pickup</dt><dd>{b.pickup?.address || '—'} {pickupLink && <a href={pickupLink} target="_blank" rel="noreferrer">map</a>}</dd>
            <dt>Destination</dt><dd>{b.destination?.address || '—'}</dd>
            <dt>Notes</dt><dd>{b.notes || '—'}</dd>
            <dt>Patient live location</dt>
            <dd>{patientLink ? <><a href={patientLink} target="_blank" rel="noreferrer">map</a> · {fmtDate(tracking.doc?.updatedAt)}</> : '—'}</dd>
            <dt>Created</dt><dd>{fmtDate(b.createdAt)}</dd>
          </dl>
        </div>
        <div className="card">
          <h3>Dispatch & driver</h3>
          <dl>
            <dt>Dispatch round</dt><dd>{b.dispatchRound ?? 0}{b.searchRadiusKm ? ` · radius ${b.searchRadiusKm} km` : ''}</dd>
            <dt>Drivers offered</dt><dd>{(b.offeredDriverIds ?? []).length}</dd>
            <dt>Offer expires</dt><dd>{fmtDate(b.offerExpiresAt)}</dd>
            <dt>Driver</dt>
            <dd>{b.driver ? <>{b.driver.name} · <a href={`tel:${b.driver.phone}`}>{b.driver.phone}</a> · {b.driver.ambulanceRegistration}</> : '—'}</dd>
            <dt>Driver location</dt>
            <dd>{driverLink ? <><a href={driverLink} target="_blank" rel="noreferrer">map</a> · {fmtDate(driverLoc.doc?.updatedAt)}</> : '—'}</dd>
            <dt>Fare estimate</dt>
            <dd>{b.fareEstimate ? `${npr(b.fareEstimate.low)} – ${npr(b.fareEstimate.high)} (approx.)` : '—'}</dd>
            <dt>Payment</dt><dd>{label(b.payment?.status ?? 'unpaid')} {b.payment?.amount ? npr(b.payment.amount) : ''} {b.payment?.method ? `· ${b.payment.method}` : ''}</dd>
          </dl>
        </div>
      </div>

      {searching && (
        <div className="card">
          <h3>Manual assignment</h3>
          <p className="muted small">
            Available, verified drivers nearest to the pickup (straight-line distance). Assigning sends the request to that
            driver; they must still accept it. Call them first if possible.
          </p>
          <ErrorBox error={available.error} />
          {available.loading ? <Loading /> : candidates.length === 0 ? <Empty text="No drivers are available right now." /> : (
            <table>
              <thead><tr><th>Driver</th><th>Distance</th><th>Last update</th><th /></tr></thead>
              <tbody>
                {candidates.map((c) => (
                  <tr key={c.id}>
                    <td><Link to={`/drivers/${c.id}`}>{c.id.slice(0, 8)}</Link> {c.ambulanceType && <span className="muted">· {label(c.ambulanceType)}</span>}</td>
                    <td>{c.dist.toFixed(1)} km</td>
                    <td>{fmtDate(c.updatedAt)}</td>
                    <td>
                      <ActionButton kind="secondary" confirm="Assign this driver to the booking?" onRun={() => call('adminAssignDriver', { bookingId: id, driverId: c.id })}>
                        Assign
                      </ActionButton>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
      )}

      <div className="card">
        <h3>Status history</h3>
        <ol className="timeline">
          {[...(b.statusHistory ?? [])]
            .sort((x, y) => (toDate(x.at)?.getTime() ?? 0) - (toDate(y.at)?.getTime() ?? 0))
            .map((e, i) => (
              <li key={i}><Badge value={e.status} /> {fmtDate(e.at)} {e.by && <span className="muted small">by {String(e.by).slice(0, 8)}</span>}</li>
            ))}
        </ol>
      </div>
    </Page>
  );
}
