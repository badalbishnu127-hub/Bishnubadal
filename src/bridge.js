// Gives the page its sign-in, saving and AI in the phone app (Firebase in place of the claude.ai page features).
import { initializeApp } from 'firebase/app';
import { initializeAuth, indexedDBLocalPersistence, onAuthStateChanged, GoogleAuthProvider, signInWithCredential, signOut, deleteUser } from 'firebase/auth';
import { getFirestore, collection, query, where, getDocs, doc, setDoc } from 'firebase/firestore';
import { getFunctions, httpsCallable } from 'firebase/functions';
import { SocialLogin } from '@capgo/capacitor-social-login';
import cfg from '../eg.config.json';

const on = !!(cfg.firebase && cfg.googleWebClientId);
let auth, fs, fn, user = null, ready = Promise.resolve();
if (on) {
  const app = initializeApp(cfg.firebase);
  auth = initializeAuth(app, { persistence: indexedDBLocalPersistence });
  fs = getFirestore(app);
  fn = getFunctions(app);
  ready = new Promise(r => { const off = onAuthStateChanged(auth, u => { user = u; off(); r(); }); });
}
const wrap = s => ({ docs: s.docs.map(d => ({ id: d.id, data: () => d.data() })) });
const db = { collection: path => ({
  doc: id => ({ set: v => path === 'library' ? Promise.resolve() : setDoc(doc(fs, path, id), v) }), // the server fills the library
  get: async () => wrap(await getDocs(collection(fs, path))),
  where: (a, o, b) => ({ get: async () => wrap(await getDocs(query(collection(fs, path), where(a, o, b)))) }),
}) };
const b64 = blob => new Promise((ok, no) => { const r = new FileReader(); r.onload = () => ok(String(r.result).split(',')[1]); r.onerror = no; r.readAsDataURL(blob); });
const sample = {
  limits: async () => ({ webSearch: true, images: true }),
  json: async (task, _prompt, opts = {}) => {
    const send = { ...task };
    if (opts.images?.[0]) send.image = await b64(opts.images[0]);
    const call = httpsCallable(fn, 'ask', { timeout: 540000 })(send);
    const stop = new Promise((_, no) => opts.signal?.addEventListener('abort', () => no(new Error('stopped')), { once: true }));
    try { return (await Promise.race([call, stop])).data.value; }
    catch (e) { if (e.code === 'functions/resource-exhausted') e.code = 'rate_limited'; throw e; }
  },
};
window.claude = { use: async name => { await ready; if (!on || !user) return null; return { sample: cfg.aiReady ? sample : null, db, user: { id: async () => user.uid } }[name] || null; } };
window.EG = { need: () => on && cfg.aiReady ? 'Sign in with Google first, at the top of the page.' : 'This part opens soon. The ready-made questions work now.' };

const signIn = async () => {
  await SocialLogin.initialize({ google: { webClientId: cfg.googleWebClientId, iOSClientId: cfg.googleIosClientId, mode: 'online' } });
  const { result } = await SocialLogin.login({ provider: 'google', options: {} });
  await signInWithCredential(auth, GoogleAuthProvider.credential(result.idToken));
  location.reload();
};
const leave = async () => { await signOut(auth); try { await SocialLogin.logout({ provider: 'google' }); } catch {} localStorage.clear(); location.reload(); };
document.addEventListener('DOMContentLoaded', async () => {
  const box = document.getElementById('acct'); await ready; if (!on) return;
  const add = (t, f) => { const b = document.createElement('button'); b.type = 'button'; b.className = 'quiet'; b.textContent = t; b.onclick = f; box.append(b); return b; };
  const note = document.createElement('span'); note.setAttribute('role', 'status');
  if (!user) { const b = add('Sign in with Google', async () => { b.disabled = true; try { await signIn(); } catch { note.textContent = 'Sign-in did not work. Try again.'; b.disabled = false; } }); }
  else {
    note.textContent = user.displayName || user.email || 'Signed in'; add('Sign out', leave);
    let sure = false;
    const d = add('Delete my account', async () => {
      if (!sure) { sure = true; d.textContent = 'Tap again to delete everything'; return; }
      d.disabled = true;
      try { if (cfg.aiReady) await httpsCallable(fn, 'deleteAccount')(); else await deleteUser(auth.currentUser); await leave(); } catch { note.textContent = 'Could not delete the account. Sign out, sign in again, then retry.'; d.disabled = false; }
    });
  }
  box.append(note);
});
