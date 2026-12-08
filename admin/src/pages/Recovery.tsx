import { useState } from 'react';
import { collection, doc, limit, query, serverTimestamp, updateDoc, where } from 'firebase/firestore';
import { auth, db } from '../firebase';
import { useQuery } from '../hooks';
import { ActionButton, Badge, Empty, ErrorBox, Loading, Page } from '../ui';
import { fmtDate } from '../util';

export default function Recovery() {
  const [status, setStatus] = useState('open');
  const { docs, loading, error } = useQuery(
    () => query(collection(db, 'recovery_requests'), where('status', '==', status), limit(200)),
    [status],
  );
  const rows = docs.filter((d) => d.kind === 'request');

  const close = (id: string, next: string) => async () => {
    const note = window.prompt('Internal note (what was done, how identity was verified):');
    if (note === null) return;
    await updateDoc(doc(db, 'recovery_requests', id), {
      status: next,
      adminNote: note,
      handledBy: auth.currentUser?.uid ?? null,
      updatedAt: serverTimestamp(),
    });
  };

  return (
    <Page
      title="Account recovery requests"
      actions={
        <select value={status} onChange={(e) => setStatus(e.target.value)}>
          <option value="open">Open</option>
          <option value="resolved">Resolved</option>
          <option value="rejected">Rejected</option>
        </select>
      }
    >
      <p className="muted small">
        Requests from people who lost access to their registered number. Verify identity out-of-band (call the contact
        number, check ID) before changing anything. Phone numbers are changed in the Firebase console (Authentication).
      </p>
      <ErrorBox error={error} />
      {loading ? <Loading /> : rows.length === 0 ? <Empty text="No requests." /> : (
        <table>
          <thead><tr><th>Received</th><th>Name</th><th>Registered phone</th><th>Contact phone</th><th>Email</th><th>Details</th><th>Status</th><th /></tr></thead>
          <tbody>
            {rows.map((r) => (
              <tr key={r.id}>
                <td>{fmtDate(r.createdAt)}<div className="muted small">Ref {r.id.slice(0, 8).toUpperCase()}</div></td>
                <td>{r.fullName}</td>
                <td>{r.registeredPhone}</td>
                <td><a href={`tel:${r.contactPhone}`}>{r.contactPhone}</a></td>
                <td>{r.email || '—'}</td>
                <td className="message">{r.details}{r.adminNote && <div className="muted small">Note: {r.adminNote}</div>}</td>
                <td><Badge value={r.status} /></td>
                <td className="actions">
                  {r.status === 'open' && (
                    <>
                      <ActionButton onRun={close(r.id, 'resolved')}>Mark resolved</ActionButton>
                      <ActionButton kind="secondary" onRun={close(r.id, 'rejected')}>Reject</ActionButton>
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
