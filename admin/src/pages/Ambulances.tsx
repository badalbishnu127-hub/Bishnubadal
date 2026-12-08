import { Link } from 'react-router-dom';
import { collection, limit, query } from 'firebase/firestore';
import { db } from '../firebase';
import { useQuery } from '../hooks';
import { Badge, Empty, ErrorBox, Loading, Page } from '../ui';
import { fmtDate, label } from '../util';

export default function Ambulances() {
  const ambs = useQuery(() => query(collection(db, 'ambulances'), limit(500)), []);
  const locs = useQuery(() => query(collection(db, 'driver_locations'), limit(1000)), []);
  const locById = new Map(locs.docs.map((l) => [l.id, l]));

  return (
    <Page title="Ambulances">
      <ErrorBox error={ambs.error || locs.error} />
      {ambs.loading ? (
        <Loading />
      ) : ambs.docs.length === 0 ? (
        <Empty text="No ambulances registered." />
      ) : (
        <table>
          <thead>
            <tr>
              <th>Registration</th>
              <th>Type</th>
              <th>Model</th>
              <th>Presence</th>
              <th>Last location update</th>
              <th>Driver</th>
            </tr>
          </thead>
          <tbody>
            {ambs.docs.map((a) => {
              const l = locById.get(a.id);
              const presence = !l?.online ? 'offline' : l.bookingId ? 'on trip' : l.available ? 'available' : 'busy';
              return (
                <tr key={a.id}>
                  <td>{a.registrationNumber}</td>
                  <td>{label(a.type)}</td>
                  <td>{a.model || '—'}</td>
                  <td>
                    <Badge value={presence} tone={presence === 'available' ? 'green' : presence === 'offline' ? 'grey' : 'orange'} />
                  </td>
                  <td>{fmtDate(l?.updatedAt)}</td>
                  <td>
                    <Link to={`/drivers/${a.id}`}>Open driver</Link>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      )}
    </Page>
  );
}
