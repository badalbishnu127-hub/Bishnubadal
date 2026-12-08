import { useState } from 'react';
import { Link } from 'react-router-dom';
import { collection, limit, orderBy, query, where } from 'firebase/firestore';
import { db } from '../firebase';
import { useQuery } from '../hooks';
import { Badge, Empty, ErrorBox, Loading, Page } from '../ui';
import { fmtDate } from '../util';

export default function Drivers() {
  const [status, setStatus] = useState('pending');
  const { docs, loading, error } = useQuery(() => {
    const c = collection(db, 'drivers');
    return status === 'all'
      ? query(c, limit(300))
      : query(c, where('verificationStatus', '==', status), orderBy('submittedAt', 'desc'), limit(300));
  }, [status]);

  return (
    <Page
      title="Drivers"
      actions={
        <select value={status} onChange={(e) => setStatus(e.target.value)}>
          <option value="pending">Awaiting verification</option>
          <option value="approved">Approved</option>
          <option value="rejected">Rejected</option>
          <option value="all">All</option>
        </select>
      }
    >
      <ErrorBox error={error} />
      {loading ? (
        <Loading />
      ) : docs.length === 0 ? (
        <Empty text="No drivers in this list." />
      ) : (
        <table>
          <thead>
            <tr>
              <th>Name</th>
              <th>Phone</th>
              <th>Licence</th>
              <th>Area</th>
              <th>Submitted</th>
              <th>Verification</th>
              <th>Trips</th>
              <th />
            </tr>
          </thead>
          <tbody>
            {docs.map((d) => (
              <tr key={d.id}>
                <td>{d.fullName || '—'}</td>
                <td>{d.phone}</td>
                <td>{d.licenseNumber || '—'}</td>
                <td>{d.serviceAreaName || '—'}</td>
                <td>{fmtDate(d.submittedAt)}</td>
                <td>
                  <Badge value={d.verificationStatus} />
                </td>
                <td>{d.completedTrips ?? 0}</td>
                <td>
                  <Link className="btn secondary small" to={`/drivers/${d.id}`}>
                    {d.verificationStatus === 'pending' ? 'Review' : 'Open'}
                  </Link>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </Page>
  );
}
