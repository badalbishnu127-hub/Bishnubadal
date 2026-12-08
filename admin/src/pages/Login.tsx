import { useState } from 'react';
import { GoogleAuthProvider, signInWithEmailAndPassword, signInWithPopup } from 'firebase/auth';
import { auth } from '../firebase';
import { errMsg } from '../util';

export default function Login() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const run = async (fn: () => Promise<unknown>) => {
    setBusy(true);
    setError(null);
    try {
      await fn();
    } catch (e) {
      setError(errMsg(e));
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="center-card">
      <img src="/logo.png" alt="AMBULINK" width={64} height={64} />
      <h2>AMBULINK Admin</h2>
      <p className="muted">Authorised administrators only.</p>
      <form
        onSubmit={(e) => {
          e.preventDefault();
          run(() => signInWithEmailAndPassword(auth, email.trim(), password));
        }}
      >
        <input type="email" placeholder="Email" value={email} onChange={(e) => setEmail(e.target.value)} required autoComplete="username" />
        <input type="password" placeholder="Password" value={password} onChange={(e) => setPassword(e.target.value)} required autoComplete="current-password" />
        <button className="btn primary" disabled={busy}>
          Sign in
        </button>
      </form>
      <button className="btn secondary" disabled={busy} onClick={() => run(() => signInWithPopup(auth, new GoogleAuthProvider()))}>
        Sign in with Google
      </button>
      {error && <div className="error">{error}</div>}
    </div>
  );
}
