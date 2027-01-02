// What the phone app has in place of the claude.ai page features: Google and Apple sign-in, saving, AI through our server, and live rates and news.
import { Capacitor, CapacitorHttp } from '@capacitor/core';
import { initializeApp } from 'firebase/app';
import { initializeAuth, indexedDBLocalPersistence, onAuthStateChanged, GoogleAuthProvider, OAuthProvider, signInWithCredential, signOut } from 'firebase/auth';
import { getFirestore, collection, query, limit, getDocs, getDoc, doc, setDoc, deleteDoc } from 'firebase/firestore';
import { getFunctions, httpsCallable } from 'firebase/functions';
import { SocialLogin } from '@capgo/capacitor-social-login';
import cfg from '../hastatara.config.json';

const on = !!(cfg.firebase && cfg.googleWebClientId);
let auth, fs, fn, user = null, admin = false, ready = Promise.resolve();
if (on) {
  const app = initializeApp(cfg.firebase);
  auth = initializeAuth(app, { persistence: indexedDBLocalPersistence }); fs = getFirestore(app); fn = getFunctions(app);
  ready = new Promise(r => { const off = onAuthStateChanged(auth, async u => { off(); user = u; try { admin = (await u?.getIdTokenResult())?.claims.admin === true; } catch {} r(); }); });
}
const call = (name, data) => httpsCallable(fn, name, { timeout: 300000 })(data).then(r => r.data), one = s => ({ id: s.id, exists: s.exists(), data: () => s.data() });
const list = q => ({ get: async () => { const s = await getDocs(q); return { docs: s.docs.map(one), metadata: s.metadata }; }, limit: n => list(query(q, limit(n))) });
const db = { doc: p => ({ get: async () => one(await getDoc(doc(fs, p))), set: v => setDoc(doc(fs, p), v), delete: () => deleteDoc(doc(fs, p)) }), collection: p => list(collection(fs, p)) };
const caps = { db, user: { id: async () => user?.uid ?? null, isOwner: async () => admin } };
window.claude = { use: async name => { await ready; return on ? caps[name] || null : null; } };

const b64 = blob => new Promise((ok, no) => { const r = new FileReader(); r.onload = () => ok(String(r.result).split(',')[1]); r.onerror = no; r.readAsDataURL(blob); });
const need = async () => { await ready; if (!on) throw { code: 'soon' }; if (!user) throw { code: 'login' }; };
const tell = e => { throw { code: { 'functions/resource-exhausted': 'day', 'functions/failed-precondition': 'off', 'functions/unauthenticated': 'login' }[e?.code] || e?.code || 'upstream_error' }; };
const signIn = async kind => {
  if (kind === 'apple') {
    const raw = crypto.randomUUID() + crypto.randomUUID(), hash = [...new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(raw)))].map(b => b.toString(16).padStart(2, '0')).join('');
    await SocialLogin.initialize({ apple: {} });
    const { result } = await SocialLogin.login({ provider: 'apple', options: { scopes: ['email', 'name'], nonce: hash } });
    await signInWithCredential(auth, new OAuthProvider('apple.com').credential({ idToken: result.idToken, rawNonce: raw }));
  } else {
    await SocialLogin.initialize({ google: { webClientId: cfg.googleWebClientId, iOSClientId: cfg.googleIosClientId, mode: 'online' } });
    const { result } = await SocialLogin.login({ provider: 'google', options: {} });
    await signInWithCredential(auth, GoogleAuthProvider.credential(result.idToken));
  }
  try { if ((await call('hello')).admin) await auth.currentUser.getIdToken(true); } catch {}
  location.reload();
};
const leave = async () => { const k = user.providerData[0]?.providerId === 'apple.com' ? 'apple' : 'google'; await signOut(auth); try { await SocialLogin.logout({ provider: k }); } catch {} for (const x of Object.keys(localStorage)) if (x.startsWith('ht_') && !/lang|i18n|live/.test(x)) localStorage.removeItem(x); location.reload(); };
window.HT = {
  live: lang => HTLive.live(async u => { const r = await CapacitorHttp.get({ url: u, responseType: 'text', connectTimeout: 12000, readTimeout: 15000 }); if (r.status !== 200) throw 0; return typeof r.data === 'string' ? r.data : JSON.stringify(r.data); }, lang),
  async ask(kind, { style, lang, ...data }, o = {}) {
    await need(); if (o.images?.[0]) data.image = await b64(o.images[0]);
    const stop = new Promise((_, no) => o.signal?.addEventListener('abort', () => no({ code: 'cancelled' }), { once: true }));
    const r = await Promise.race([call('ask', { kind, ...data }), stop]).catch(tell); if (!o.json) o.onText?.({ text: r.value, delta: r.value }); return r.value;
  },
  async words(code) { await need(); const r = await call('words', { code }).catch(tell); return [r.w, null, r.n]; },
  status: t => !on ? t('soon') : user ? user.displayName || user.email || t('acct') : t('guest'),
  buttons(box, err, t) {
    box.textContent = ''; if (!on) return;
    const add = (k, f, c) => { const b = document.createElement('button'); b.type = 'button'; b.textContent = t(k); if (c) b.className = c; b.onclick = async () => { b.disabled = true; err.textContent = ''; try { await f(b); } catch { err.textContent = t('loginbad'); } b.disabled = false; }; box.append(b); return b; };
    if (!user) { add('gin', () => signIn('google'), 'go'); if (Capacitor.getPlatform() === 'ios') add('ain', () => signIn('apple')); return; }
    add('out', leave); let sure = false; add('kill', async b => { if (!sure) { sure = true; b.textContent = t('delq'); return; } await call('deleteAccount'); await leave(); });
  },
};
