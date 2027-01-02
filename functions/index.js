import Anthropic from '@anthropic-ai/sdk';
import { readFileSync } from 'node:fs';
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { defineSecret, defineString } from 'firebase-functions/params';
import './prompts.js';

initializeApp();
const { prompts, TOPICS } = globalThis.HTPrompts, { base, names, langs } = JSON.parse(readFileSync(new URL('./words.json', import.meta.url), 'utf8'));
const db = getFirestore(), API_KEY = defineSecret('ANTHROPIC_API_KEY'), MODEL = defineString('CLAUDE_MODEL', { default: 'claude-sonnet-5-6' }), ADMINS = defineString('ADMIN_EMAILS', { default: '' });
const DAILY = 15, opts = { secrets: [API_KEY], timeoutSeconds: 300, memory: '512MiB', maxInstances: 20 }; // at most 15 AI answers per person per day
const bad = m => new HttpsError('invalid-argument', m), text = (v, n) => String(v ?? '').slice(0, n), must = a => { if (!a) throw new HttpsError('unauthenticated', 'Sign in first.'); return a.uid; };
const spend = (uid, max, n = 1) => db.runTransaction(async t => {
  const ref = db.doc('quota/' + uid), day = new Date(Date.now() + 20700000).toISOString().slice(0, 10), q = (await t.get(ref)).data(), used = q?.day === day ? q.n : 0;
  if (used + n > max) throw new HttpsError('resource-exhausted', 'Daily limit reached.'); t.set(ref, { day, n: used + n });
});
export const parse = s => { const t = s.replace(/```(?:json)?/g, ''), a = t.indexOf('{'), z = t.lastIndexOf('}'); try { return JSON.parse(t.slice(a, z + 1)); } catch { throw new HttpsError('internal', 'The answer was not readable.'); } };
async function claude(input, image) {
  const messages = typeof input === 'string' ? [{ role: 'user', content: image ? [{ type: 'image', source: { type: 'base64', media_type: 'image/jpeg', data: image } }, { type: 'text', text: input }] : input }] : input;
  const r = await new Anthropic({ apiKey: API_KEY.value() }).messages.stream({ model: MODEL.value(), max_tokens: 12000, messages }).finalMessage();
  const s = r.content.filter(b => b.type === 'text').map(b => b.text).join(''); if (!s) throw new HttpsError('internal', 'No answer.'); return s;
}
// The phone sends facts, never a prompt: the prompt and its rules are built here.
export const ask = onCall(opts, async ({ auth, data }) => {
  const uid = must(auth), kind = data?.kind, lang = langs[data?.code]; if (!lang) throw bad('Unknown language.');
  const c = (await db.doc('config/app').get()).data() || {}; if (!['read', 'daily', 'ask', 'palm'].includes(kind)) throw bad('Unknown request.'); if (c[kind] === false) throw new HttpsError('failed-precondition', 'Switched off.');
  const d = { lang, style: text(c.sty, 1200), facts: text(data.facts, 14000) }; let image;
  if (kind === 'palm') { image = data.image; d.side = data.side === 'left' ? 'left' : 'right'; if (typeof image !== 'string' || image.length > 5e6 || !/^[A-Za-z0-9+/=]+$/.test(image)) throw bad('The photo is missing or too large.'); }
  else if (!d.facts) throw bad('Nothing to read.');
  if (kind === 'read') d.topic = Object.hasOwn(TOPICS, data.topic) ? data.topic : 'all'; if (kind === 'daily') d.gochar = text(data.gochar, 600);
  if (kind === 'ask') { d.q = text(data.q, 500).trim(); if (!d.q) throw bad('Ask something.'); d.chat = (Array.isArray(data.chat) ? data.chat : []).slice(-5).map(m => ({ q: text(m?.q, 500), a: text(m?.a, 3000) })).filter(m => m.q && m.a); }
  await spend(uid, c.max > 0 ? Math.min(c.max, DAILY) : DAILY); const s = await claude(prompts[kind](d), image); return { value: kind === 'palm' ? parse(s) : s };
});
// Each language is translated once, then shared with everyone.
export const words = onCall(opts, async ({ auth, data }) => {
  const uid = must(auth), code = String(data?.code), lang = langs[code]; if (!lang || ['ne', 'rn', 'hi', 'en'].includes(code)) throw bad('Unknown language.');
  const ks = Object.keys(base), ref = db.doc('i18n/' + code), old = (await ref.get()).data(); if (old?.n_ === ks.length) return old;
  await spend(uid, DAILY, 5); const part = a => Object.fromEntries(a.map(k => [k, base[k]])), cut = [], go = async w => parse(await claude(prompts.i18n({ lang, words: w })));
  for (let i = 0; i < ks.length; i += 90) cut.push(ks.slice(i, i + 90)); const [n, ...got] = await Promise.all([go(names), ...cut.map(a => go(part(a)))]), all = Object.assign({}, ...got), w = {}; for (const k of ks) if (typeof all[k] === 'string') w[k] = all[k].slice(0, 600);
  const x = { w, n: Object.fromEntries(Object.keys(names).filter(k => Array.isArray(n[k]) && n[k].length === names[k].length).map(k => [k, n[k].map(String)])), n_: ks.length }; if (Object.keys(w).length > ks.length * .9) await ref.set(x); return x;
});
// Marks the owner's accounts as admin. The addresses are set at deploy, not in the code.
export const hello = onCall(async ({ auth }) => {
  const uid = must(auth), list = ADMINS.value().toLowerCase().split(/[,\s]+/).filter(Boolean), admin = auth.token.email_verified === true && list.includes(String(auth.token.email).toLowerCase());
  if (admin !== (auth.token.admin === true)) await getAuth().setCustomUserClaims(uid, admin ? { admin: true } : null); return { admin };
});
export const deleteAccount = onCall(async ({ auth }) => { const uid = must(auth); await db.recursiveDelete(db.collection('data/users/' + uid)); await Promise.all(['usage', 'feedback', 'quota'].map(c => db.doc(c + '/' + uid).delete())); await getAuth().deleteUser(uid); return { ok: true }; });
