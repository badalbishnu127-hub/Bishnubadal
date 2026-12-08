import { useState } from 'react';
import { collection, limit, orderBy, query, where } from 'firebase/firestore';
import { call, db } from '../firebase';
import { useQuery } from '../hooks';
import { ActionButton, Badge, Empty, ErrorBox, Loading, Page } from '../ui';
import { fmtDate } from '../util';

export default function Users() {
  const [role, setRole] = useState('all');
  const [phone, setPhone] = useState('');
  const [search, setSearch] = useState('');
  const { docs, loading, error } = useQuery(() => {
    const c = collection(db, 'users');
    if (search) return query(c, where('phone', '==', search));
    if (role !== 'all') return query(c, where('role', '==', role), limit(200));
    return query(c, orderBy('createdAt', 'desc'), limit(200));
  }, [role, search]);

  const toggle = async (uid: string, suspend: boolean) => {
    let reason: string | null = null;
    if (suspend) {
      reason = window.prompt('Reason for suspension (shown in the audit log):');
      if (!reason) return;
    }
    await call('adminSetUserSuspended', { uid, suspended: suspend, reason: reason ?? undefined });
  };

  return (
    <Page
      title="Users"
      actions={
        <>
          <select value={role} onChange={(e) => setRole(e.target.value)}>
            <option value="all">All roles (latest 200)</option>
            <option value="patient">Patients</option>
            <option value="driver">Drivers</option>
          </select>
          <form
            className="row"
            onSubmit={(e) => {
              e.preventDefault();
              setSearch(phone.trim());
            }}
          >
            <input placeholder="Exact phone e.g. +9779841234567" value={phone} onChange={(e) => setPhone(e.target.value)} />
            <button className="btn secondary">Search</button>
            {search && (
              <button type="button" className="btn secondary" onClick={() => { setSearch(''); setPhone(''); }}>
                Clear
              </button>
            )}
          </form>
        </>
      }
    >
      <ErrorBox error={error} />
      {loading ? (
        <Loading />
      ) : docs.length === 0 ? (
        <Empty text="No users found." />
      ) : (
        <table>
          <thead>
            <tr>
              <th>Name</th>
              <th>Phone</th>
              <th>Email</th>
              <th>Role</th>
              <th>Joined</th>
              <th>Status</th>
              <th />
            </tr>
          </thead>
          <tbody>
            {docs.map((u) => (
              <tr key={u.id}>
                <td>{u.displayName || '—'}</td>
                <td>{u.phone}</td>
                <td>{u.email || '—'}</td>
                <td>{u.role ? <Badge value={u.role} tone="navy" /> : <span className="muted">not chosen</span>}</td>
                <td>{fmtDate(u.createdAt)}</td>
                <td>{u.suspended ? <Badge value="suspended" tone="red" /> : <Badge value="active" tone="green" />}</td>
                <td>
                  {u.suspended ? (
                    <ActionButton kind="secondary" onRun={() => toggle(u.id, false)} confirm="Reinstate this account?">
                      Reinstate
                    </ActionButton>
                  ) : (
                    <ActionButton kind="danger" onRun={() => toggle(u.id, true)}>
                      Suspend
                    </ActionButton>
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
