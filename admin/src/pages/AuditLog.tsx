import { collection, limit, orderBy, query } from 'firebase/firestore';
import { db } from '../firebase';
import { useQuery } from '../hooks';
import { Empty, ErrorBox, Loading, Page } from '../ui';
import { fmtDate } from '../util';

export default function AuditLog() {
  const { docs, loading, error } = useQuery(() => query(collection(db, 'audit_logs'), orderBy('createdAt', 'desc'), limit(200)), []);
  return (
    <Page title="Audit log">
      <ErrorBox error={error} />
      {loading ? <Loading /> : docs.length === 0 ? <Empty text="No entries." /> : (
        <table>
          <thead><tr><th>When</th><th>Action</th><th>Actor</th><th>Target</th><th>Details</th></tr></thead>
          <tbody>
            {docs.map((e) => (
              <tr key={e.id}>
                <td>{fmtDate(e.createdAt)}</td>
                <td>{e.action}</td>
                <td>{e.actorRole} {e.actorId ? String(e.actorId).slice(0, 8) : ''}</td>
                <td>{e.bookingId || e.targetId || '—'}</td>
                <td className="message"><code>{e.details ? JSON.stringify(e.details) : ''}</code></td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </Page>
  );
}
