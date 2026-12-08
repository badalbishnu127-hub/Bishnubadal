import { NavLink, Navigate, Route, Routes } from 'react-router-dom';
import { logout, useAuth } from './auth';
import { configMissing } from './firebase';
import { Loading } from './ui';
import Login from './pages/Login';
import Dashboard from './pages/Dashboard';
import Users from './pages/Users';
import Drivers from './pages/Drivers';
import DriverDetail from './pages/DriverDetail';
import Ambulances from './pages/Ambulances';
import Bookings from './pages/Bookings';
import BookingDetail from './pages/BookingDetail';
import Complaints from './pages/Complaints';
import ServiceAreas from './pages/ServiceAreas';
import Tariffs from './pages/Tariffs';
import Recovery from './pages/Recovery';
import AuditLog from './pages/AuditLog';

const NAV: [string, string][] = [
  ['/', 'Overview'],
  ['/bookings/active', 'Active bookings'],
  ['/bookings/critical', 'Critical'],
  ['/bookings/history', 'Booking history'],
  ['/drivers', 'Drivers'],
  ['/ambulances', 'Ambulances'],
  ['/users', 'Users'],
  ['/complaints', 'Complaints'],
  ['/recovery', 'Account recovery'],
  ['/areas', 'Service areas'],
  ['/tariffs', 'Tariffs'],
  ['/audit', 'Audit log'],
];

export default function App() {
  const { user, isAdmin, loading } = useAuth();
  if (configMissing) {
    return (
      <div className="center-card">
        <h2>Firebase configuration missing</h2>
        <p>
          Copy <code>admin/.env.example</code> to <code>admin/.env.local</code>, fill in the Firebase web app
          config, then rebuild. See docs/SETUP.md.
        </p>
      </div>
    );
  }
  if (loading) return <Loading />;
  if (!user) return <Login />;
  if (!isAdmin) {
    return (
      <div className="center-card">
        <h2>Not authorised</h2>
        <p>
          {user.email ?? user.uid} is signed in but does not have administrator access. An existing administrator
          must grant it with <code>scripts/set-admin.mjs</code>. If access was just granted, sign out and in again.
        </p>
        <button className="btn secondary" onClick={logout}>
          Sign out
        </button>
      </div>
    );
  }
  return (
    <div className="layout">
      <aside className="sidebar">
        <div className="brand">
          <img src="/logo.png" alt="" width={32} height={32} />
          <div>
            <strong>AMBULINK</strong>
            <small>Admin</small>
          </div>
        </div>
        <nav>
          {NAV.map(([to, text]) => (
            <NavLink key={to} to={to} end={to === '/'}>
              {text}
            </NavLink>
          ))}
        </nav>
        <div className="sidebar-foot">
          <small>{user.email}</small>
          <button className="btn secondary small" onClick={logout}>
            Sign out
          </button>
        </div>
      </aside>
      <main className="content">
        <Routes>
          <Route path="/" element={<Dashboard />} />
          <Route path="/bookings/:view" element={<Bookings />} />
          <Route path="/booking/:id" element={<BookingDetail />} />
          <Route path="/drivers" element={<Drivers />} />
          <Route path="/drivers/:id" element={<DriverDetail />} />
          <Route path="/ambulances" element={<Ambulances />} />
          <Route path="/users" element={<Users />} />
          <Route path="/complaints" element={<Complaints />} />
          <Route path="/recovery" element={<Recovery />} />
          <Route path="/areas" element={<ServiceAreas />} />
          <Route path="/tariffs" element={<Tariffs />} />
          <Route path="/audit" element={<AuditLog />} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </main>
    </div>
  );
}
