import { useState } from 'react';
import { Link } from 'react-router-dom';
import { collection, doc, limit, orderBy, query, serverTimestamp, updateDoc, where } from 'firebase/firestore';
import { auth, db } from '../firebase';
import { useQuery } from '../hooks';
import { ActionButton, Badge, Empty, ErrorBox, Loading, Page } from '../ui';
import { fmtDate, label } from '../util';

export default function Complaints() {
  const [status, setStatus] = useState('open');
  const { docs, loading, error } = useQuery(
    () => query(collection(db, 'complaints'), where('status', '==', status), orderBy('createdAt', 'desc'), limit(200)),
    [status],
  );

  const setState = (id: string, next: string) => async () => {
    const note = next === 'in_review' ? null : window.prompt('Resolution note (internal):');
    if (next !== 'in_review' && note === null) return;
    await updateDoc(doc(db, 'complaints', id), {
      status: next,
      updatedAt: serverTimestamp(),
      ...(note !== null ? { adminNote: note, resolvedAt: serverTimestamp(), resolvedBy: auth.currentUser?.uid ?? null } : {}),
    });
  };

  return (
    <Page
      title="Complaints"
      actions={
        <select value={status} onChange={(e) => setStatus(e.target.value)}>
          <option value="open">Open</option>
          <option value="in_review">In review</option>
          <option value="resolved">Resolved</option>
          <option value="dismissed">Dismissed</option>
        </select>
      }
    >
      <ErrorBox error={error} />
      {loading ? <Loading /> : docs.length === 0 ? <Empty text="Nothing here." /> : (
        <table>
          <thead><tr><th>Received</th><th>Category</th><th>From</th><th>Message</th><th>Booking</th><th>Status</th><th /></tr></thead>
          <tbody>
            {docs.map((c) => (
              <tr key={c.id}>
                <td>{fmtDate(c.createdAt)}</td>
                <td>{label(c.category)}</td>
                <td>{label(c.userRole)}<div className="muted small">{String(c.userId).slice(0, 8)}</div></td>
                <td className="message">{c.message}{c.adminNote && <div className="muted small">Note: {c.adminNote}</div>}</td>
                <td>{c.bookingId ? <Link to={`/booking/${c.bookingId}`}>{c.bookingId.slice(0, 8)}</Link> : '—'}</td>
                <td><Badge value={c.status} /></td>
                <td className="actions">
                  {c.status === 'open' && <ActionButton kind="secondary" onRun={setState(c.id, 'in_review')}>Review</ActionButton>}
                  {(c.status === 'open' || c.status === 'in_review') && (
                    <>
                      <ActionButton onRun={setState(c.id, 'resolved')}>Resolve</ActionButton>
                      <ActionButton kind="secondary" onRun={setState(c.id, 'dismissed')}>Dismiss</ActionButton>
                    </>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </Page>
  );
}
