import { useParams } from 'react-router-dom';
import { doc } from 'firebase/firestore';
import { call, db } from '../firebase';
import { useDoc } from '../hooks';
import { ActionButton, Badge, ErrorBox, Loading, Page } from '../ui';
import { fmtDate, label, npr, toDate } from '../util';

function DocLink({ name, url }: { name: string; url?: string | null }) {
  if (!url) return <li className="missing">{name}: not uploaded</li>;
  const isPdf = /\.pdf(\?|$)/i.test(decodeURIComponent(url));
  return (
    <li>
      <a href={url} target="_blank" rel="noreferrer noopener">
        {name}
      </a>
      {!isPdf && (
        <a href={url} target="_blank" rel="noreferrer noopener">
          <img className="doc-thumb" src={url} alt={name} loading="lazy" />
        </a>
      )}
    </li>
  );
}

export default function DriverDetail() {
  const { id = '' } = useParams();
  const driver = useDoc(doc(db, 'drivers', id), [id]);
  const amb = useDoc(doc(db, 'ambulances', id), [id]);
  const user = useDoc(doc(db, 'users', id), [id]);
  const d = driver.doc;
  const a = amb.doc;

  if (driver.loading) return <Loading />;
  if (!d) return <ErrorBox error={driver.error ?? 'Driver not found.'} />;

  const review = (decision: 'approve' | 'reject') => async () => {
    let reason: string | undefined;
    if (decision === 'reject') {
      const r = window.prompt('Reason for rejection (sent to the driver):');
      if (!r) return;
      reason = r;
    } else if (!window.confirm('Approve this driver? They will be able to go online and receive emergency requests.')) {
      return;
    }
    await call('adminReviewDriver', { driverId: id, decision, reason });
  };

  return (
    <Page
      title={d.fullName || 'Driver'}
      actions={
        d.verificationStatus === 'pending' || d.verificationStatus === 'approved' ? (
          <>
            {d.verificationStatus === 'pending' && (
              <ActionButton onRun={review('approve')}>Approve</ActionButton>
            )}
            <ActionButton kind="danger" onRun={review('reject')}>
              {d.verificationStatus === 'approved' ? 'Revoke approval' : 'Reject'}
            </ActionButton>
          </>
        ) : null
      }
    >
      <ErrorBox error={driver.error || amb.error} />
      <div className="grid2">
        <div className="card">
          <h3>Driver</h3>
          <dl>
            <dt>Verification</dt>
            <dd><Badge value={d.verificationStatus} /></dd>
            {d.rejectionReason && (<><dt>Rejection reason</dt><dd>{d.rejectionReason}</dd></>)}
            <dt>Phone</dt><dd>{d.phone}</dd>
            <dt>Email</dt><dd>{user.doc?.email || '—'}</dd>
            <dt>Licence no.</dt><dd>{d.licenseNumber || '—'}</dd>
            <dt>Licence expiry</dt><dd>{fmtDate(d.licenseExpiry)} <ExpiryFlag v={d.licenseExpiry} /></dd>
            <dt>Driving experience</dt><dd>{EXPERIENCE[d.experience] ?? '—'}</dd>
            <dt>Service area</dt><dd>{d.serviceAreaName || '—'}</dd>
            <dt>Emergency contact</dt><dd>{d.emergencyContactName ? `${d.emergencyContactName} (${d.emergencyContactPhone})` : '—'}</dd>
            <dt>Submitted</dt><dd>{fmtDate(d.submittedAt)}</dd>
            <dt>Online</dt><dd>{d.isOnline ? 'Yes' : 'No'}</dd>
            <dt>Trips / rating</dt><dd>{d.completedTrips ?? 0} trips · {d.rating ? `${Number(d.rating).toFixed(1)} ★ (${d.ratingCount})` : 'no ratings'}</dd>
            <dt>Cash recorded</dt><dd>{npr(d.totalCashCollected ?? 0)}</dd>
            <dt>Account</dt><dd>{user.doc?.suspended ? <Badge value="suspended" tone="red" /> : 'active'}</dd>
          </dl>
        </div>
        <div className="card">
          <h3>Vehicle</h3>
          {a ? (
            <dl>
              <dt>Kind</dt><dd>{label(a.kind ?? 'ambulance')}</dd>
              <dt>Registration</dt><dd>{a.registrationNumber}</dd>
              {(a.kind ?? 'ambulance') === 'ambulance' && (<><dt>Type</dt><dd>{label(a.type)}</dd></>)}
              <dt>Model</dt><dd>{a.model || '—'}</dd>
              <dt>Bluebook valid until</dt><dd>{fmtDate(a.bluebookValidUntil)} <ExpiryFlag v={a.bluebookValidUntil} /></dd>
            </dl>
          ) : (
            <p className="muted">No ambulance registered.</p>
          )}
        </div>
      </div>
      <div className="card">
        <h3>Documents</h3>
        <p className="muted small">Check that names, numbers and expiry dates match and that the documents are legible and current.</p>
        <ul className="docs">
          <DocLink name="Driver photo" url={d.photoUrl} />
          <DocLink name="Driving licence" url={d.licensePhotoUrl} />
          <DocLink name="Vehicle photo" url={a?.vehiclePhotoUrl} />
          <DocLink name="Bluebook" url={a?.bluebookUrl} />
          <DocLink name="Insurance" url={a?.insuranceUrl} />
          <DocLink name="Ambulance permit" url={a?.permitUrl} />
        </ul>
      </div>
    </Page>
  );
}

const EXPERIENCE: Record<string, string> = {
  lt1: 'Less than 1 year',
  '1-2': '1–2 years',
  '3-5': '3–5 years',
  '6-10': '6–10 years',
  '10+': '10+ years',
};

/** Red "expired" tag when a document date is in the past. */
function ExpiryFlag({ v }: { v: unknown }) {
  const d = toDate(v);
  if (!d || d.getTime() > Date.now()) return null;
  return <Badge value="expired" tone="red" />;
}
