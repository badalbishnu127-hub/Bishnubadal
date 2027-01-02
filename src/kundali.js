// Hastatara kundali engine: sidereal (Lahiri) positions, whole-sign houses, Vimshottari dasha, Bikram Sambat.
// Needs astronomy.js (Astronomy Engine, MIT licence) loaded first.
(function (root) {
const A = root.Astronomy;
// Days in each BS month, minus 29, for BS 2000-2084 (two public tables agree on these years).
const BS = '132321110102 223222101011 223321101011 232321110012 132321110102 223222101011 223321101011 232321110012 222322011002 223222101011 223321101011 232321110012 222322011011 223222101011 223321101011 232321110012 222322011011 223222101011 232321101011 232321110102 222322101011 223222101011 232321110011 232321110102 222322101011 223222101011 232321110012 132321110102 223222101011 223231101011 232321110012 132321110102 223222101011 223321101011 232321110012 132322011002 223222101011 223321101011 232321110012 222322011011 223222101011 223321101011 232321110012 222322011011 223222101011 232321101011 232321110012 222322101011 223222101011 232321110011 232321110102 222322101011 223222101011 232321110011 232321110102 223222101011 223231101011 232321110012 132321110102 223222101011 223321101011 232321110012 132322010102 223222101011 223321101011 232321110012 222322011002 223222101011 223321101011 232321110012 222322011011 223222101011 232321101011 232321110012 222322101011 223222101011 232321110011 232321110102 222322101011 223222101011 232321110011 232321110102 223222101011 223222101011 223221110111'.split(' ').map(r => [...r].map(d => +d + 29));
const BS0 = 2000, EPOCH = Date.UTC(1943, 3, 14), DAY = 864e5, rad = Math.PI / 180;
const norm = x => ((x % 360) + 360) % 360;
function bsToAd(y, m, d) {            // m is 1-12
  if (!BS[y - BS0] || m < 1 || m > 12 || d < 1 || d > BS[y - BS0][m - 1]) return null;
  let n = d - 1;
  for (let i = BS0; i < y; i++) n += BS[i - BS0].reduce((a, b) => a + b);
  for (let i = 0; i < m - 1; i++) n += BS[y - BS0][i];
  const t = new Date(EPOCH + n * DAY);
  return [t.getUTCFullYear(), t.getUTCMonth() + 1, t.getUTCDate()];
}
function adToBs(y, m, d) {
  let n = Math.round((Date.UTC(y, m - 1, d) - EPOCH) / DAY);
  if (n < 0) return null;
  for (let i = 0; i < BS.length; i++) for (let k = 0; k < 12; k++) { if (n < BS[i][k]) return [BS0 + i, k + 1, n + 1]; n -= BS[i][k]; }
  return null;
}
const bsDays = (y, m) => BS[y - BS0]?.[m - 1] || 32;
// Offset of a zone from UTC in ms at an instant, from the browser's own zone history.
function offsetAt(ms, tz) {
  const p = {}; new Intl.DateTimeFormat('en-US', { timeZone: tz, hourCycle: 'h23', era: 'short', year: 'numeric', month: 'numeric', day: 'numeric', hour: 'numeric', minute: 'numeric', second: 'numeric' }).formatToParts(new Date(ms)).forEach(x => p[x.type] = x.value);
  return Date.UTC(+p.year, p.month - 1, +p.day, +p.hour, +p.minute, +p.second) - Math.floor(ms / 1000) * 1000;
}
function localToUtc(y, m, d, h, mi, tz) {
  const t = Date.UTC(y, m - 1, d, h, mi); let u = t - offsetAt(t, tz);
  return t - offsetAt(u, tz);
}
const localDay = (ms, tz) => new Date(ms + offsetAt(ms, tz));
function nut(T) { const om = 125.04452 - 1934.136261 * T, L = 280.4665 + 36000.7698 * T, l = 218.3165 + 481267.8813 * T; return (-17.2 * Math.sin(om * rad) - 1.32 * Math.sin(2 * L * rad) - 0.23 * Math.sin(2 * l * rad) + 0.21 * Math.sin(2 * om * rad)) / 3600; }
// Lahiri (Chitrapaksha): 23.857092 deg at J2000, carried by general precession.
const ayan = T => 23.857092 + (5028.796195 * T + 1.1054348 * T * T) / 3600;
const cent = time => time.tt / 36525;
function trop(body, time) {
  const v = A.RotateVector(A.Rotation_EQJ_ECT(time), A.GeoVector(body, time, true));
  return norm(Math.atan2(v.y, v.x) / rad);
}
const sid = (body, time) => { const T = cent(time); return norm(trop(body, time) - nut(T) - ayan(T)); };
function rahu(time) { const T = cent(time); return norm(125.0445479 - 1934.1362891 * T + 0.0020754 * T * T - ayan(T)); } // mean node
function ascendant(time, lat, lon) {
  const T = cent(time), e = A.e_tilt ? A.e_tilt(time).tobl : 23.4392911 - 0.0130042 * T;
  const th = norm(A.SiderealTime(time) * 15 + lon) * rad, E = e * rad;
  const a = Math.atan2(Math.cos(th), -(Math.sin(th) * Math.cos(E) + Math.tan(lat * rad) * Math.sin(E))) / rad;
  return norm(a - nut(T) - ayan(T));
}
const BODIES = ['Sun', 'Moon', 'Mars', 'Mercury', 'Jupiter', 'Venus', 'Saturn'];
const NAK = 360 / 27, SEQ = ['Ketu', 'Venus', 'Sun', 'Moon', 'Mars', 'Rahu', 'Jupiter', 'Saturn', 'Mercury'], YRS = [7, 20, 6, 10, 7, 18, 16, 19, 17];
const LORD = ['Mars', 'Venus', 'Mercury', 'Moon', 'Sun', 'Mercury', 'Venus', 'Mars', 'Jupiter', 'Saturn', 'Saturn', 'Jupiter'];
const EXALT = { Sun: 0, Moon: 1, Mars: 9, Mercury: 5, Jupiter: 3, Venus: 11, Saturn: 6 };
const YEAR = 365.25 * DAY;
const navamsa = l => Math.floor(l / (10 / 3)) % 12;
const place = l => ({ lon: l, sign: Math.floor(l / 30), deg: l % 30, nak: Math.floor(l / NAK), pada: Math.floor((l % NAK) / (NAK / 4)) + 1, nav: navamsa(l) });
function dashas(moon, birth) {
  const n = Math.floor(moon / NAK), f = (moon % NAK) / NAK, out = []; let i = n % 9, t = birth - f * YRS[i] * YEAR;
  for (let k = 0; k < 9; k++, i = (i + 1) % 9) {
    const m = { lord: SEQ[i], start: t, end: t + YRS[i] * YEAR, sub: [] }; let s = t;
    for (let q = 0; q < 9; q++) { const j = (i + q) % 9, e = s + YRS[i] * YRS[j] / 120 * YEAR; m.sub.push({ lord: SEQ[j], start: s, end: e }); s = e; }
    out.push(m); t = m.end;
  }
  return out;
}
function sunTimes(ms, lat, lon, tz) { // sunrise and sunset of the local civil day
  const d = localDay(ms, tz), start = localToUtc(d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate(), 0, 0, tz), o = new A.Observer(lat, lon, 0);
  const g = dir => { const r = A.SearchRiseSet('Sun', o, dir, new Date(start), 1); return r ? r.date.getTime() : null; };
  return { rise: g(1), set: g(-1) };
}
function panchang(ms, lat, lon, tz) {
  const time = A.MakeTime(new Date(ms)), s = sid('Sun', time), m = sid('Moon', time), el = norm(m - s), st = sunTimes(ms, lat, lon, tz), d = localDay(ms, tz);
  let wd = d.getUTCDay(); if (st.rise && ms < st.rise) wd = (wd + 6) % 7; // the Hindu day starts at sunrise
  const h = Math.floor(el / 6); // half-tithis
  return { tithi: Math.floor(el / 12), nak: Math.floor(m / NAK), yoga: Math.floor(norm(s + m) / NAK), karana: h === 0 ? 10 : h >= 57 ? h - 50 : (h - 1) % 7, weekday: wd, moonSign: Math.floor(m / 30), sunSign: Math.floor(s / 30), ...st, bs: adToBs(d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate()), ad: [d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate()] };
}
function chart(b) { // b: {ad:[y,m,d], time:'HH:MM'|null, lat, lon, tz}
  const known = !!b.time, [h, mi] = (b.time || '12:00').split(':').map(Number), ms = localToUtc(...b.ad, h, mi, b.tz), time = A.MakeTime(new Date(ms)), next = A.MakeTime(new Date(ms + 36e5));
  const P = {};
  for (const n of BODIES) { const l = sid(n, time), mv = ((sid(n, next) - l + 540) % 360) - 180; P[n] = { ...place(l), retro: mv < 0 }; }
  P.Rahu = { ...place(rahu(time)), retro: true }; P.Ketu = { ...place(norm(rahu(time) + 180)), retro: true };
  const asc = known ? place(ascendant(time, b.lat, b.lon)) : null, base = known ? asc.sign : P.Moon.sign;
  for (const n in P) {
    const p = P[n]; p.house = (p.sign - base + 12) % 12 + 1;
    if (n in EXALT) p.state = p.sign === EXALT[n] ? 'exalted' : p.sign === (EXALT[n] + 6) % 12 ? 'debilitated' : LORD[p.sign] === n ? 'own' : '';
  }
  const from = (a, c) => (P[a].sign - P[c].sign + 12) % 12 + 1, kendra = [1, 4, 7, 10], yog = [];
  if (kendra.includes(from('Jupiter', 'Moon'))) yog.push('gajakesari');
  if (P.Sun.sign === P.Mercury.sign) yog.push('budhaditya');
  if (P.Moon.sign === P.Mars.sign) yog.push('chandramangal');
  if (known) for (const [n, y] of [['Mars', 'ruchaka'], ['Mercury', 'bhadra'], ['Jupiter', 'hamsa'], ['Venus', 'malavya'], ['Saturn', 'shasha']]) if (kendra.includes(P[n].house) && P[n].state && P[n].state !== 'debilitated') yog.push(y);
  const mars = [1, 2, 4, 7, 8, 12].includes(P.Mars.house);
  const ds = dashas(P.Moon.lon, ms);
  // Is the birth Moon sign or nakshatra uncertain when the time is unknown?
  let moonSure = true;
  if (!known) { const q = [[0, 0], [23, 59]].map(([H, M]) => place(sid('Moon', A.MakeTime(new Date(localToUtc(...b.ad, H, M, b.tz)))))); moonSure = q[0].nak === q[1].nak && q[0].sign === q[1].sign; }
  return { ms, known, asc, base, planets: P, yogas: yog, manglik: mars, dashas: ds, moonSure, panchang: panchang(ms, b.lat, b.lon, b.tz), ayanamsa: ayan(cent(time)) };
}
function sadeSati(moonSign, ms) { const s = Math.floor(sid('Saturn', A.MakeTime(new Date(ms))) / 30), h = (s - moonSign + 12) % 12 + 1; return h === 12 ? 1 : h === 1 ? 2 : h === 2 ? 3 : 0; }
const gochar = ms => { const t = A.MakeTime(new Date(ms)), o = {}; for (const n of BODIES) o[n] = Math.floor(sid(n, t) / 30); o.Rahu = Math.floor(rahu(t) / 30); o.Ketu = (o.Rahu + 6) % 12; return o; };

// ---------- calendar: lunar months and festivals, for Kathmandu ----------
const KTM = [27.7172, 85.324, 'Asia/Kathmandu'];
const elong = ms => { const t = A.MakeTime(new Date(ms)); return norm(trop('Moon', t) - trop('Sun', t)); };
const tithiAt = ms => Math.floor(elong(ms) / 12);
const moons = new Map(); // new moon before each day
function newMoonBefore(ms) { const k = Math.floor(ms / DAY); for (let i = k; i > k - 31; i--) { const v = moons.get(i); if (v && v <= ms) { if (ms - v < 29.2 * DAY) return v; break; } } let t = A.SearchMoonPhase(0, new Date(ms - 31 * DAY), 32).date.getTime(); for (;;) { const n = A.SearchMoonPhase(0, new Date(t + 20 * DAY), 20).date.getTime(); moons.set(Math.floor(t / DAY), t); if (n > ms) return t; t = n; } }
const lunars = new Map();
// Amanta month, 0 = Chaitra; leap when the Sun enters no new sign in it.
function lunarMonth(ms) { const a = newMoonBefore(ms); if (!lunars.has(a)) { const b = A.SearchMoonPhase(0, new Date(a + 20 * DAY), 20).date.getTime(), s = x => Math.floor(sid('Sun', A.MakeTime(new Date(x))) / 30), i = s(a); lunars.set(a, { m: (i + 1) % 12, leap: i === s(b) }); } return lunars.get(a); }
// [amanta month, tithi 0-29, name key, moment that decides the day, 'last' if the later of two days counts]
const FEST = [[0, 8, 'ramnavami', 'noon'], [1, 14, 'buddha', 'rise'], [3, 14, 'guru', 'rise'], [4, 4, 'nagpanchami', 'rise'], [4, 14, 'janai', 'rise'], [4, 22, 'krishna', 'mid'], [4, 29, 'father', 'rise'], [5, 2, 'teej', 'rise'], [5, 4, 'rishi', 'rise'], [5, 13, 'indra', 'rise'], [6, 0, 'ghata', 'rise'], [6, 6, 'phulpati', 'noon'], [6, 7, 'ashtami', 'noon'], [6, 8, 'navami', 'rise'], [6, 9, 'dashami', 'noon'], [6, 14, 'kojagrat', 'eve'], [6, 29, 'laxmi', 'eve'], [7, 0, 'gobar', 'rise'], [7, 1, 'bhaitika', 'rise'], [7, 5, 'chhath', 'rise'], [8, 14, 'yomari', 'rise'], [10, 4, 'saraswati', 'rise'], [10, 28, 'shivaratri', 'mid'], [11, 14, 'holi', 'eve'], [11, 29, 'ghode', 'rise'], [0, 29, 'mother', 'rise']];
const SOLAR = { '1-1': 'newyear', '1-11': 'loktantra', '2-15': 'republic', '3-15': 'ropain', '4-1': 'sauneSan', '6-3': 'constitution', '9-27': 'prithvi', '10-1': 'maghe', '10-16': 'martyrs', '11-7': 'democracy' };
const facts = new Map();
function dayFacts(y, m, d) { // Gregorian date in Kathmandu
  const k = y + '-' + m + '-' + d; if (facts.has(k)) return facts.get(k);
  const st = sunTimes(localToUtc(y, m, d, 12, 0, KTM[2]), ...KTM), at = { rise: st.rise, noon: (st.rise + st.set) / 2, eve: st.set + 36e5, mid: (st.rise + st.set) / 2 + DAY / 2 }, t = {};
  for (const w in at) { const L = lunarMonth(at[w]); t[w] = { i: tithiAt(at[w]), m: L.m, leap: L.leap }; }
  facts.set(k, t); return t;
}
const step = (a, n) => { const t = new Date(Date.UTC(a[0], a[1] - 1, a[2]) + n * DAY); return [t.getUTCFullYear(), t.getUTCMonth() + 1, t.getUTCDate()]; };
function festivals(ad, bs) {
  const a = dayFacts(...ad), p = dayFacts(...step(ad, -1)), n = dayFacts(...step(ad, 1)), out = [];
  const s = SOLAR[bs[1] + '-' + bs[2]]; if (s) out.push(s);
  for (const [m, i, key, w] of FEST) {
    const is = x => !x[w].leap && x[w].m === m && x[w].i === i;
    if (is(a) ? !is(p) : !is(n) && !is(p) && !a[w].leap && (a[w].m === m && a[w].i < i && (n[w].i > i || n[w].m !== a[w].m || n[w].leap !== a[w].leap) && a[w].i === i - 1)) out.push(key);
  }
  return out;
}
function monthDays(y, m) {
  if (!BS[y - BS0]) return []; const out = [], first = bsToAd(y, m, 1);
  for (let d = 1; d <= bsDays(y, m); d++) { const ad = step(first, d - 1), t = dayFacts(...ad).rise; out.push({ d, ad, wd: new Date(Date.UTC(ad[0], ad[1] - 1, ad[2])).getUTCDay(), tithi: t.i, leap: t.leap, fest: festivals(ad, [y, m, d]) }); }
  return out;
}
function upcoming(n) { let b = adToBs(...(x => [x.getUTCFullYear(), x.getUTCMonth() + 1, x.getUTCDate()])(localDay(Date.now(), KTM[2]))), out = []; const t0 = b; for (let k = 0; k < 8 && out.length < n; k++) { for (const d of monthDays(b[0], b[1])) if ((k || d.d >= t0[2]) && d.fest.length && out.length < n) out.push({ bs: [b[0], b[1], d.d], ...d }); b = b[1] === 12 ? [b[0] + 1, 1, 1] : [b[0], b[1] + 1, 1]; } return out; }
root.Kundali = { monthDays, upcoming, BSMIN: BS0, BSMAX: BS0 + BS.length - 1, chart, panchang, bsToAd, adToBs, bsDays, sadeSati, gochar, localToUtc, localDay, LORD, SEQ };
})(typeof window === 'undefined' ? globalThis : window);
