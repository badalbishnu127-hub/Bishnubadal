import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { call } from '../firebase';
import { ErrorBox, Loading, Page } from '../ui';
import { errMsg, npr } from '../util';

type Stats = Record<string, number>;

const TILES: [keyof Stats & string, string, string?][] = [
  ['criticalActive', 'Critical active', '/bookings/critical'],
  ['activeBookings', 'Active bookings', '/bookings/active'],
  ['bookings24h', 'Bookings (24h)'],
  ['onlineDrivers', 'Drivers online'],
  ['pendingDrivers', 'Drivers awaiting verification', '/drivers'],
  ['approvedDrivers', 'Approved drivers'],
  ['drivers', 'Driver profiles'],
  ['patients', 'Patients'],
  ['users', 'Users'],
  ['completed', 'Completed trips'],
  ['cancelled', 'Cancelled bookings'],
  ['openComplaints', 'Open complaints', '/complaints'],
];

export default function Dashboard() {
  const [stats, setStats] = useState<Stats | null>(null);
  const [error, setError] = useState<string | null>(null);
  const load = useCallback(() => {
    setError(null);
    call<Stats>('adminGetStats')
      .then(setStats)
      .catch((e) => setError(errMsg(e)));
  }, []);
  useEffect(() => {
    load();
    const t = setInterval(load, 60_000);
    return () => clearInterval(t);
  }, [load]);

  return (
    <Page title="Overview" actions={<button className="btn secondary" onClick={load}>Refresh</button>}>
      <ErrorBox error={error} />
      {!stats && !error && <Loading />}
      {stats && (
        <>
          <div className="tiles">
            {TILES.map(([k, text, to]) => {
              const body = (
                <>
                  <div className={`tile-value ${k === 'criticalActive' && stats[k] > 0 ? 'red' : ''}`}>{stats[k] ?? 0}</div>
                  <div className="tile-label">{text}</div>
                </>
              );
              return to ? (
                <Link key={k} to={to} className="tile link">
                  {body}
                </Link>
              ) : (
                <div key={k} className="tile">
                  {body}
                </div>
              );
            })}
            <div className="tile">
              <div className="tile-value">{npr(stats.cashCollectedNpr ?? 0)}</div>
              <div className="tile-label">Cash recorded as collected by drivers</div>
            </div>
          </div>
          <p className="muted small">Counts refresh every minute. Cash totals are driver-reported, not verified settlements.</p>
        </>
      )}
    </Page>
  );
}
