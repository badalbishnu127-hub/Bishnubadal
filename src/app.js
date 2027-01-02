{
const $ = i => document.getElementById(i), K = Kundali, esc = s => String(s ?? '').replace(/[&<>"']/g, c => '&#' + c.charCodeAt(0) + ';');
const ls = { get(k, d) { try { return JSON.parse(localStorage.getItem('ht_' + k)) ?? d; } catch { return d; } }, set(k, v) { try { localStorage.setItem('ht_' + k, JSON.stringify(v)); } catch {} } };
const GR = ['Sun', 'Moon', 'Mars', 'Mercury', 'Jupiter', 'Venus', 'Saturn', 'Rahu', 'Ketu'], COL = { life: '#ff3b3b', head: '#2aa8ff', heart: '#ff4fc3', fate: '#ffd21c', sun: '#ff8a1c', mercury: '#35d07f', marriage: '#b48cff' };
const TOP = ['all', 'nature', 'work', 'love', 'money', 'ahead'];
let lang = ls.get('lang', 'ne'), extra = null, people = ls.get('people', []), cur = ls.get('cur', null), cal = 'bs', city = null, cities = null, editing = null, side = 'right', chartKind = 'lagna', topic = 'all', photos = {}, ctl = null;
let sample = null, sampleTried = false, db = null, uid = null, owner = false, cfg = { palm: true, read: true, ask: true, daily: true, live: true, max: 0, ann: '', sty: '' };
if (!LANGS.some(l => l[0] === lang)) lang = 'ne';

// ---------- words ----------
const IX = { ne: 0, rn: 1, hi: 2, en: 3 }, t = k => extra?.w?.[k] || (W[k] || [k, k, k, k])[IX[lang] ?? 3];
const names = k => { const d = lang === 'ne' || lang === 'hi'; if (extra?.n?.[k]) return extra.n[k]; if (lang === 'hi' && HINDI[k]) return HINDI[k].split(','); if (d && DEVA[k]) return DEVA[k].split(','); if (lang !== 'rn' && LATIN[k + 'En']) return LATIN[k + 'En'].split(','); return LATIN[k].split(','); };
const gname = g => names('graha')[GR.indexOf(g)], num = x => lang === 'ne' ? String(x).replace(/\d/g, d => '०१२३४५६७८९'[d]) : String(x);
const langName = () => LANGS.find(l => l[0] === lang)[2];
const bsText = a => a ? `${num(a[0])} ${names('bs')[a[1] - 1]} ${num(a[2])}` : '', adText = a => `${num(a[2])} ${names('ad')[a[1] - 1]} ${num(a[0])}`;
const nep = () => ['ne', 'rn', 'mai', 'new', 'taj', 'thr'].includes(lang);
// Past the BS table, the month is the Sun's sidereal sign; that is what a BS month is.
const solar = ms => { const d = new Date(ms), m = K.gochar(ms).Sun + 1; return [d.getUTCFullYear() + (m >= 10 || (m === 9 && d.getUTCMonth() === 0) ? (d.getUTCMonth() > 10 ? 57 : 56) : m === 12 && d.getUTCMonth() < 4 ? 56 : 57), m]; };
const till = ms => t('until').replace('{x}', monthYear(ms));
const monthYear = ms => { const d = new Date(ms), a = [d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate()], b = nep() && (K.adToBs(...a) || solar(ms)); return b ? `${num(b[0])} ${names('bs')[b[1] - 1]}` : `${names('ad')[a[1] - 1]} ${num(a[0])}`; };
const clock = (ms, tz) => { const d = K.localDay(ms, tz); return num(d.getUTCHours() + ':' + String(d.getUTCMinutes()).padStart(2, '0')); };
function tithiText(i) { const n = names('tithi'), pk = names('paksha'); return pk[i < 15 ? 0 : 1] + ' ' + (i === 29 ? n[15] : n[i % 15]); }
async function setLang(l) {
  if (!IX.hasOwnProperty(l)) {
    let x = ls.get('i18n_' + l, null), base = Object.fromEntries(Object.entries(W).map(([k, v]) => [k, v[3]])), n = Object.keys(base).length;
    if (x?.n_ !== n) { x = null; try { const s = db && await db.doc('i18n/' + l).get(); if (s?.exists && s.data().n_ === n) x = JSON.parse(JSON.stringify(s.data())); } catch {} }
    if (!x) {
      bar(t('translating')); $('lang').disabled = true;
      try {
        const ask = o => ai('i18n', { lang: LANGS.find(a => a[0] === l)[2], words: o }, { json: true });
        const ks = Object.keys(base), part = a => Object.fromEntries(a.map(k => [k, base[k]])), cut = []; for (let i = 0; i < ks.length; i += 90) cut.push(ks.slice(i, i + 90));
        const nn = { graha: LATIN.grahaEn.split(','), rashi: LATIN.rashiEn.split(','), day: LATIN.dayEn.split(','), ad: LATIN.ad.split(',') };
        const got = window.HT ? await HT.words(l) : await Promise.all([ask(nn), ...cut.map(a => ask(part(a)))]), c = got[0], a = Object.assign({}, ...got.slice(1));
        const w = {}; for (const k of ks) { const v = a[k]; if (typeof v === 'string') w[k] = v; }
        const nz = {}; for (const k in nn) if (Array.isArray(c?.[k]) && c[k].length === nn[k].length) nz[k] = c[k].map(String);
        if (Object.keys(w).length < ks.length * .9) throw { code: 'invalid_json' };
        x = { w, n: nz, n_: n }; ls.set('i18n_' + l, x); if (owner && db) db.doc('i18n/' + l).set(x).catch(() => {});
      } catch (e) { bar(errText(e), 6000); $('lang').value = lang; $('lang').disabled = false; return; }
      $('lang').disabled = false; bar(cfg.ann);
    }
    extra = x;
  } else extra = null;
  lang = l; ls.set('lang', l); render();
}
let barT; function bar(s, ms) { clearTimeout(barT); $('bar').hidden = !s; $('bar').textContent = s || ''; if (ms) barT = setTimeout(() => bar(cfg.ann), ms); }

// ---------- AI ----------
const errText = e => ({ login: t('guest'), soon: t('soon'), not_granted: t('e_ai'), sampling_disabled: t('e_ai'), not_declared: t('e_ai'), capability_disabled: t('e_ai'), images_unavailable: t('e_ai'), session_expired: t('e_ai'), rate_limited: t('e_rate'), image_rejected: t('e_img'), day: t('e_day'), off: t('off'), cancelled: '' })[e?.code] ?? t('e_any');
// kind and data pick the prompt; in the phone app the server builds the same prompt itself.
async function ai(kind, data, o = {}) {
  data = { lang: langName(), style: cfg.sty, ...data };
  if (window.HT) { if (!await consent()) throw { code: 'cancelled' }; return HT.ask(kind, { ...data, code: lang }, o); }
  if (!sample && !sampleTried) { sample = await window.claude?.use('sample') ?? null; sampleTried = true; }
  if (!sample) throw { code: 'not_granted' };
  const { json, ...opt } = o, p = HTPrompts.prompts[kind](data); return json ? sample.json(p, opt) : (await sample(p, { cache: false, ...opt })).text;
}
function consent() { if (ls.get('consent', false)) return true; const d = $('ok'); d.showModal(); return new Promise(r => { $('ok_y').onclick = () => { ls.set('consent', true); d.onclose = null; d.close(); r(true); }; $('ok_n').onclick = () => d.close(); d.onclose = () => r(false); }); }
const dayKey = () => { const d = new Date(); return [d.getFullYear(), d.getMonth() + 1, d.getDate()].join('-'); };
function allow(k) { if (!cfg[k]) throw { code: 'off' }; const u = ls.get('use', {}); if (cfg.max > 0 && u.d === dayKey() && u.n >= cfg.max && !owner) throw { code: 'day' }; }
function used(k) { const u = ls.get('use', {}), d = dayKey(); ls.set('use', { d, n: u.d === d ? u.n + 1 : 1 }); note('usage', o => { o.c = { ...o.c, [k]: (o.c?.[k] || 0) + 1 }; o.t = o.d === d ? (o.t || 0) + 1 : 1; o.d = d; o.l = lang; }).catch(() => {}); }
// One document per person in usage and feedback: only that person and the admin can read it.
async function note(col, change) { if (!db || !uid) throw 0; const r = db.doc(col + '/' + uid), s = await r.get(), o = s.exists ? JSON.parse(JSON.stringify(s.data())) : {}; change(o); await r.set(o); }
const whyEn = w => ({ lord: () => `lord of ${w.h} is ${w.g} in house ${w.b}${w.st ? ', ' + w.st : ''}`, occ: () => `house ${w.h} holds ${w.gs.join(', ')}`, jup: () => `Jupiter aspects ${w.h}`, sat: () => `Saturn aspects ${w.h}`, kar: () => `significator ${w.g} ${w.st}` })[w.k]();
function facts(p) {
  const o = [`Name: ${p.name || '-'}`];
  if (p.ad) {
    const c = K.chart(p), P = c.planets, R = LATIN.rashi.split(','), N = LATIN.nak.split(','), now = Date.now(), m = c.dashas.find(d => now >= d.start && now < d.end), s = m?.sub.find(d => now >= d.start && now < d.end), iso = x => new Date(x).toISOString().slice(0, 7);
    const age = Math.floor((now - c.ms) / 31557600000), nx = m ? m.sub.filter(d => d.end > now).slice(0, 4) : [];
    o.push(`Age: ${age}`, `KUNDALI (sidereal, Lahiri). Birth time ${c.known ? 'known' : 'UNKNOWN: no ascendant; houses are counted from the Moon sign'}.${c.moonSure ? '' : ' The Moon changed sign or nakshatra that day, so those and the dasha are uncertain.'}`,
      c.asc ? `Ascendant: ${R[c.asc.sign]}, ${N[c.asc.nak]} pada ${c.asc.pada}` : '', ...GR.map(g => `${g}: ${R[P[g].sign]} ${P[g].deg.toFixed(1)} deg, house ${P[g].house}, ${N[P[g].nak]} pada ${P[g].pada}${P[g].state ? ', ' + P[g].state : ''}${P[g].retro && !/Rahu|Ketu/.test(g) ? ', retrograde' : ''}`),
      `Yogas found: ${c.yogas.join(', ') || 'none of the ones checked'}. Mangal dosha by position: ${c.manglik ? 'yes' : 'no'}. Sade sati now: ${K.sadeSati(P.Moon.sign, now) ? 'phase ' + K.sadeSati(P.Moon.sign, now) : 'no'}.`,
      m ? `Current Vimshottari: ${m.lord} mahadasha until ${iso(m.end)}, ${s?.lord} antardasha until ${iso(s?.end || m.end)}. Next antardashas: ${nx.map(d => `${d.lord} ${iso(d.start)} to ${iso(d.end)}`).join('; ')}` : '');
    const f = Bhavishya.read(c, now); o.push('RULE FINDINGS (houses ' + (c.known ? 'from the ascendant' : 'from the Moon') + '):', ...f.areas.filter(a => !(age < 18 && a.id === 'love')).map(a => `${a.id}: ${a.v}; ${a.why.map(w => whyEn(w)).join('; ')}`), `Livelihood planet (lord of the 10th): ${f.job}`, ...f.periods.map(x => `${iso(x.start)} to ${iso(x.end)} ${x.maha}/${x.lord}: ${x.v}; houses ${x.themes.join(', ')}`), ...f.transits.map(x => `Transit ${x.g} in ${R[x.sign]}, place ${x.h} from Moon: ${x.good ? 'favourable' : 'patience'}, until about ${iso(x.until)}`));
  } else o.push('KUNDALI: not given.');
  for (const s of ['right', 'left']) { const h = p.palm?.[s]; if (h) o.push(`PALM, ${s} hand, seen in a photo (quality ${h.quality}): shape ${h.shape}. Lines: ${h.lines.map(l => `${l.id}: ${l.seen ? l.look : 'not visible'}`).join(' | ')}. Mounts (height is hard to judge in a photo): ${h.mounts.map(m => `${m.id} ${m.level}`).join(', ')}`); }
  if (!p.palm?.right && !p.palm?.left) o.push('PALM: not given.');
  return o.filter(Boolean).join('\n');
}
function fal(el, text) { // "## " headings and paragraphs, set as text only
  el.replaceChildren(...text.split(/\n+/).filter(s => s.trim()).map(s => { const h = /^#+\s*/.test(s), e = document.createElement(h ? 'h3' : 'p'); e.dir = 'auto'; e.textContent = s.replace(/^#+\s*/, '').replace(/^[-*]\s+/, '• ').replace(/\*\*/g, ''); return e; }));
}

// ---------- people and saving ----------
const P = () => people.find(p => p.id === cur) || null;
const keep = () => { ls.set('people', people); ls.set('cur', cur); };
const plain = p => { const { synced, ...x } = p; return JSON.parse(JSON.stringify(x)); };
function save(p) { p.at = Date.now(); p.synced = false; keep(); if (db && uid) { const at = p.at; db.doc(`data/users/${uid}/${p.id}`).set(plain(p)).then(() => { if (p.at === at) { p.synced = true; keep(); } }).catch(() => {}); } }
function person() { let p = P(); if (!p) { p = { id: 'p' + crypto.randomUUID().slice(0, 12), name: '', palm: {} }; people.push(p); cur = p.id; } p.palm ??= {}; return p; }
async function connect() {
  if (!window.claude?.use) { loadLive(); return; }
  const [d, u] = await Promise.all([window.claude.use('db'), window.claude.use('user')]);
  db = d; owner = (await u?.isOwner()) ?? false; uid = await u?.id?.() ?? null;
  if (db) {
    try { const s = await db.doc('config/app').get(); if (s.exists) cfg = { ...cfg, ...s.data() }; } catch {}
    if (uid) try {
      const s = await db.collection('data/users/' + uid).get(), got = s.docs.map(x => JSON.parse(JSON.stringify({ ...x.data(), id: x.id })));
      const m = new Map(got.map(p => [p.id, { ...p, synced: true }]));
      for (const p of people) { const g = m.get(p.id); if (!g ? (!p.synced || s.metadata?.fromCache) : (p.at || 0) > (g.at || 0)) m.set(p.id, p); }
      people = [...m.values()].sort((a, b) => a.id < b.id ? -1 : 1); if (!P()) cur = people[0]?.id ?? null; keep();
      for (const p of people) if (!p.synced) save(p);
    } catch {}
  }
  bar(cfg.ann); render(); loadLive(); if (owner) adminLoad();
}

// ---------- navigation ----------
const ICON = { patro: '<path d="M4 5h16v16H4Zm0 5h16M8 3v4m8-4v4"/>', live: '<path d="M4 5h13v14H6a2 2 0 0 1-2-2Zm13 4h3v8a2 2 0 0 1-2 2M7 9h7M7 12h7M7 15h4"/>', home: '<path d="M3 11 12 4l9 7v9H3Z"/>', kundali: '<path d="M4 4h16v16H4Zm0 0 16 16M20 4 4 20M12 4l8 8-8 8-8-8Z"/>', hand: '<path d="M7 13V6a1.500 1.500 0 0 1 3 0v5-7a1.500 1.500 0 0 1 3 0v7-5a1.500 1.500 0 0 1 3 0v6-3a1.500 1.500 0 0 1 3 0v6c0 4-3 6-6 6-4 0-5-2-9-7 1-2 2-1 3 0Z"/>', reading: '<path d="M12 3l2.600 6 6.400.5-4.900 4.200 1.500 6.300L12 16.600 6.400 20l1.500-6.300L3 9.500 9.400 9Z"/>', me: '<circle cx="12" cy="8" r="4"/><path d="M4 21c1-5 4-7 8-7s7 2 8 7"/>', admin: '<path d="M4 7h10m4 0h2M4 17h2m4 0h10"/><circle cx="16" cy="7" r="2"/><circle cx="8" cy="17" r="2"/>' };
const TABS = ['home', 'patro', 'kundali', 'hand', 'reading', 'live'], views = () => [...TABS, 'me', ...(owner ? ['admin'] : [])];
const view = () => views().includes(location.hash.slice(1)) ? location.hash.slice(1) : 'home';
function show() {
  const v = view(); document.querySelectorAll('[data-v]').forEach(e => e.hidden = e.dataset.v !== v);
  $('nav').innerHTML = TABS.map(k => `<button data-go="${k}"${k === v ? ' aria-current="page"' : ''}><svg viewBox="0 0 24 24" aria-hidden="true">${ICON[k]}</svg>${esc(t(k))}</button>`).join('');
}
addEventListener('hashchange', () => { show(); scrollTo(0, 0); if (owner && view() === 'admin') adminLoad(); });
document.addEventListener('click', e => { const g = e.target.closest('[data-go]'); if (g) location.hash = g.dataset.go; });

// ---------- render ----------
function render() {
  document.documentElement.lang = IX.hasOwnProperty(lang) ? { rn: 'ne-Latn' }[lang] || lang : lang; document.documentElement.dir = /^(ar|fa|ur|ps|he)$/.test(lang) ? 'rtl' : 'ltr';
  $('brand').textContent = ['ne', 'hi', 'mai', 'bho', 'new', 'mr', 'sa'].includes(lang) ? 'हस्ततारा' : 'Hastatara';
  $('lang').innerHTML = LANGS.map(l => `<option value="${l[0]}"${l[0] === lang ? ' selected' : ''}>${l[1]}</option>`).join('');
  document.querySelectorAll('[data-t]').forEach(e => e.textContent = t(e.dataset.t)); document.querySelectorAll('[data-p]').forEach(e => e.placeholder = t(e.dataset.p));
  $('h1').className = P()?.ad ? '' : 'gold'; $('h1').style = P()?.ad ? 'background:transparent;border-color:#fff' : ''; const fb = document.querySelector('.hero [data-go=reading]'); fb.hidden = !P()?.ad; fb.className = 'gold'; fb.style = 'order:-1';
  $('h1').textContent = P()?.ad ? t('kundali') + ': ' + P().name : t('start');
  document.querySelectorAll('[data-l]').forEach(e => e.ariaLabel = t(e.dataset.l)); $('meBtn').ariaLabel = t('me');
  show(); home(); months(); patro(); liveView(); kundali(); hand(); reading(); me();
}
function home() {
  const p = P(), at = p?.ad ? p : { lat: 27.7, lon: 85.32, tz: 'Asia/Kathmandu', city: 'Kathmandu' }, c = K.panchang(Date.now(), at.lat, at.lon, at.tz), bs = bsText(c.bs), ad = adText(c.ad);
  $('tdate').textContent = (nep() ? [bs, ad] : [ad, bs + ' B.S.']).join(', ') + ' (' + at.city + ')';
  $('tpan').innerHTML = [['vara', names('day')[c.weekday]], ['tithi', tithiText(c.tithi)], ['nak', names('nak')[c.nak]], ['yoga', names('yoga')[c.yoga]], ['karana', names('karana')[c.karana]], ['moonin', names('rashi')[c.moonSign]], ...(c.rise && c.set ? [['rise', clock(c.rise, at.tz)], ['set', clock(c.set, at.tz)]] : [])].map(([k, v]) => `<dt>${esc(t(k))}</dt><dd>${esc(v)}</dd>`).join('');
  $('h_fest').innerHTML = K.upcoming(3).map(x => festRow(x.bs, x.ad, x.fest)).join('');
  $('dailyBox').hidden = !p?.ad || !cfg.daily; const d = p?.daily; if (d && d.d === dayKey() && d.l === lang) fal($('dailyOut'), d.t); else $('dailyOut').textContent = '';
}
$('dailyBtn').onclick = async () => {
  const p = P(), o = $('dailyOut'), b = $('dailyBtn'); b.disabled = true; o.textContent = t('think');
  try {
    allow('daily'); const R = LATIN.rashi.split(','), g = K.gochar(Date.now()), m = K.chart(p).planets.Moon.sign;
    const s = await ai('daily', { facts: facts(p), gochar: GR.map(x => `${x}: ${R[g[x]]}, ${(g[x] - m + 12) % 12 + 1}`).join('; ') }, { onText: ({ text }) => fal(o, text) });
    fal(o, s); p.daily = { d: dayKey(), l: lang, t: s }; save(p); used('daily');
  } catch (e) { o.textContent = errText(e); } b.disabled = false;
};

// ---------- Nepali calendar ----------
const fest = k => FESTS[k][DEVA_L() ? 0 : 1], DEVA_L = () => ['ne', 'hi', 'mai', 'bho', 'new', 'mr', 'sa', 'thr', 'taj'].includes(lang), toBs = a => K.adToBs(...a);
const festRow = (bs, ad, f) => `<div class="li"><b>${esc(names('bs')[bs[1] - 1])} ${num(bs[2])}</b><span>${f.map(k => esc(fest(k))).join(', ')}<br><span class="mute">${esc(adText(ad))}</span></span></div>`;
const todayAd = () => { const d = K.localDay(Date.now(), 'Asia/Kathmandu'); return [d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate()]; };
let cm = null, cd = null, xc = 'bs';
function patro() {
  const td = toBs(todayAd()); if (!td) return; if (!cm) { cm = [td[0], td[1]]; cd = td[2]; }
  const ds = K.monthDays(...cm), wd = (WDAY[lang] || (DEVA_L() ? WDAY.ne : extra?.n?.day?.map(x => x.slice(0, 4)).join() || WDAY.en)).split(','), tn = i => i === 29 ? names('tithi')[15] : names('tithi')[i % 15]; cd = Math.min(cd || 1, ds.length);
  $('c_t').textContent = `${names('bs')[cm[1] - 1]} ${num(cm[0])}`; const a = ds[0].ad, z = ds.at(-1).ad, mn = names('ad'); $('c_g').textContent = `${mn[a[1] - 1]}${a[0] !== z[0] ? ' ' + num(a[0]) : ''} / ${mn[z[1] - 1]} ${num(z[0])}`;
  const now = td[0] === cm[0] && td[1] === cm[1];
  $('c_d').innerHTML = wd.map(w => `<span>${esc(w)}</span>`).join('') + '<i></i>'.repeat(ds[0].wd) + ds.map(d => `<button data-d="${d.d}" aria-pressed="${d.d === cd}" class="${d.wd === 6 ? 'sat ' : ''}${d.fest.length ? 'f ' : ''}${now && d.d === td[2] ? 'today' : ''}" aria-label="${esc(d.d + ' ' + names('bs')[cm[1] - 1] + ', ' + adText(d.ad))}"><b>${num(d.d)}</b><small>${d.ad[2]}</small><small>${esc(tn(d.tithi))}</small></button>`).join('') + '<i></i>'.repeat((7 - (ds[0].wd + ds.length) % 7) % 7);
  const s = ds[cd - 1], pc = K.panchang(K.localToUtc(...s.ad, 12, 0, 'Asia/Kathmandu'), 27.7172, 85.324, 'Asia/Kathmandu'), dl = [['tithi', tithiText(s.tithi)], ['rise', clock(pc.rise, 'Asia/Kathmandu')], ['set', clock(pc.set, 'Asia/Kathmandu')], ...(s.fest.length ? [['fest', s.fest.map(fest).join(', ')]] : [])];
  $('c_i').innerHTML = `<h3>${esc(bsText([...cm, cd]))}, ${esc(names('day')[s.wd])}</h3><p style="font-weight:700">${esc(adText(s.ad))}</p><dl>${dl.map(([k, v]) => `<dt>${esc(t(k))}</dt><dd>${esc(v)}</dd>`).join('')}</dl>`;
  const fs = ds.filter(d => d.fest.length); $('c_f').innerHTML = fs.length ? fs.map(d => festRow([...cm, d.d], d.ad, d.fest)).join('') : `<p>${esc(t('nofest'))}</p>`;
  $('c_p').disabled = cm[0] === K.BSMIN && cm[1] === 1; $('c_n').disabled = cm[0] === K.BSMAX && cm[1] === 12; conv();
}
const go = n => { let m = cm[1] + n, y = cm[0]; if (m < 1) { m = 12; y--; } if (m > 12) { m = 1; y++; } cm = [y, m]; cd = 1; patro(); };
$('c_p').onclick = () => go(-1); $('c_n').onclick = () => go(1); $('c_now').onclick = () => { cm = null; patro(); };
$('c_d').onclick = e => { const b = e.target.closest('[data-d]'); if (b) { cd = +b.dataset.d; patro(); $('c_d').querySelector(`[data-d="${cd}"]`).focus({ preventScroll: true }); } };
function conv() {
  const m = $('x_m').value || '1'; $('x_m').innerHTML = names(xc).map((n, i) => `<option value="${i + 1}">${esc(n)}</option>`).join(''); $('x_m').value = m; $('x_c').querySelectorAll('button').forEach(b => b.setAttribute('aria-pressed', b.dataset.c === xc));
  const a = [+$('x_y').value, +$('x_m').value, +$('x_d').value]; if (!a[0] || !a[2]) { $('x_o').textContent = ''; return; }
  const d = new Date(Date.UTC(a[0], a[1] - 1, a[2])), r = xc === 'bs' ? K.bsToAd(...a) : d.getUTCMonth() === a[1] - 1 && d.getUTCDate() === a[2] ? K.adToBs(...a) : null, g = xc === 'bs' ? r : a;
  $('x_o').textContent = r ? (xc === 'bs' ? adText(r) : bsText(r) + ' ' + t('bs')) + ', ' + names('day')[new Date(Date.UTC(g[0], g[1] - 1, g[2])).getUTCDay()] : t('baddate');
}
$('x_y').oninput = $('x_d').oninput = $('x_m').onchange = conv; $('x_c').onclick = e => { if (e.target.dataset.c) { xc = e.target.dataset.c; conv(); } };

// ---------- rates, gold and news ----------
let lv = ls.get('live', null), lvBusy = false;
const iso = ms => new Date(ms + 20700000).toISOString().slice(0, 10), isoText = s => adText(s.split('-').map(Number)), web = u => /^https:\/\//.test(u || ''), money = (x, d = 0) => num(Number(x).toLocaleString('en-IN', { minimumFractionDigits: d, maximumFractionDigits: 2 }));
// Keep only numbers in a believable range and links that are https.
function okLive(x) {
  const n = (v, lo, hi) => typeof v === 'number' && v > lo && v < hi ? v : null, day = d => /^\d{4}-\d\d-\d\d$/.test(d) ? d : null, m = x?.metal, g = n(m?.gold, 5e4, 2e6), si = n(m?.silver, 300, 1e5);
  const fx = (Array.isArray(x?.fx?.rates) ? x.fx.rates : []).filter(r => Array.isArray(r) && /^[A-Z]{3}$/.test(r[0]) && n(r[1], 0, 1001) && n(r[2], 0, 5000) && n(r[3], 0, 5000)).map(r => r.slice(0, 4));
  return { fx: fx.length && day(x.fx.date) ? { date: x.fx.date, rates: fx } : null, metal: g && si ? { date: day(m.date), gold: g, silver: si, goldWas: n(m.goldWas, 5e4, 2e6), silverWas: n(m.silverWas, 300, 1e5), url: web(m.url) ? m.url : null } : null, news: (Array.isArray(x?.news) ? x.news : []).filter(a => a && web(a.url) && (a.t || a.ne)).slice(0, 24).map(a => ({ t: String(a.t || '').slice(0, 220), ...(a.ne ? { ne: String(a.ne).slice(0, 220), rn: String(a.rn || '').slice(0, 220) } : {}), url: a.url, src: String(a.src || '').slice(0, 40), at: +a.at || 0 })), at: +x?.at || Date.now(), ai: !!x?.ai };
}
function takeLive(x) { const o = lv || {}; lv = { ...x, fx: x.fx || o.fx || null, metal: x.metal || o.metal || null, news: x.news.length ? x.news : o.news || [] }; if (x.metal && o.metal && x.metal.date > o.metal.date && !x.metal.goldWas) { lv.metal.goldWas = o.metal.gold; lv.metal.silverWas = o.metal.silver; } else if (x.metal && o.metal && x.metal.date === o.metal.date) { lv.metal.goldWas ??= o.metal.goldWas; lv.metal.silverWas ??= o.metal.silverWas; } ls.set('live', lv); liveView(); }
async function loadLive(press) {
  if (!cfg.live || lvBusy) return; lvBusy = true; $('l_r').disabled = true; $('l_e').textContent = '';
  try {
    if (window.HT) { if (press || !lv || Date.now() - lv.at > 9e5) { const x = okLive(await HT.live(DEVA_L() || lang === 'rn' ? 'ne' : 'en')); if (!x.fx && !x.metal && !x.news.length) throw { code: 'noload' }; takeLive(x); } }
    else if (!press) { const s = db && await db.doc('live/today').get(); if (s?.exists && (!lv || s.data().at > lv.at)) takeLive(okLive(s.data())); }
    else { $('l_at').textContent = t('think'); const x = okLive(await ai('live', { today: iso(Date.now()) }, { json: true, webSearch: true, cache: false })); x.ai = true; x.at = Date.now(); if (!x.fx && !x.metal && !x.news.length) throw { code: 'noload' }; takeLive(x); if (owner && db) db.doc('live/today').set(JSON.parse(JSON.stringify(lv))).catch(() => {}); }
  } catch (e) { if (press) $('l_e').textContent = e?.code === 'noload' ? t('noload') : errText(e); }
  lvBusy = false; $('l_r').disabled = false; liveView();
}
const newsRow = a => `<a class="nw" href="${esc(a.url)}" target="_blank" rel="noopener" dir="auto">${esc((lang === 'rn' ? a.rn || a.ne : DEVA_L() && a.ne) || a.t || a.ne)}<span class="mute">${esc(a.src)}${a.at ? ', ' + esc(adText(iso(a.at).split('-').map(Number))) : ''}</span></a>`;
const change = (a, b) => !b ? '' : a === b ? t('same') : (a > b ? '▲ ' : '▼ ') + money(Math.abs(a - b));
function liveView() {
  const m = lv?.metal, f = lv?.fx, none = `<p class="mute">${esc(t('noload'))}</p>`, usd = f?.rates.find(r => r[0] === 'USD');
  $('h_live').hidden = !lv || !cfg.live; const mc = m ? [['gold', m.gold, m.goldWas], ['silver', m.silver, m.silverWas]].map(([k, v, w]) => `<div><span>${esc(t(k))}, ${esc(t('tola'))}</span><b>${DEVA_L() ? 'रु' : 'Rs'} ${money(v)}</b><span>${esc(change(v, w))}</span></div>`).join('') : '';
  $('h_rates').innerHTML = mc + (usd ? `<div><span>1 USD</span><b>${DEVA_L() ? 'रु' : 'Rs'} ${money(usd[2], 2)}</b><span>${esc(t('buy'))}</span></div>` : ''); $('h_news').innerHTML = (lv?.news || []).slice(0, 3).map(newsRow).join('');
  $('l_m').innerHTML = mc || none; $('l_ms').innerHTML = m ? `${m.date ? esc(t('asof').replace('{x}', isoText(m.date))) + '. ' : ''}${esc(t('fene'))}${m.url ? `. <a href="${esc(m.url)}" target="_blank" rel="noopener">${esc(t('src'))}</a>` : ''}` : '';
  $('l_n').innerHTML = lv?.news?.length ? lv.news.map(newsRow).join('') : none;
  $('l_f').innerHTML = f ? f.rates.map(r => `<tr><td><b>${num(r[1])} ${r[0]}</b><br><span class="mute">${esc(curName(r[0]))}</span><td>${money(r[2], 2)}<td>${money(r[3], 2)}</tr>`).join('') : ''; $('l_fs').innerHTML = f ? `${esc(t('asof').replace('{x}', isoText(f.date)))}. <a href="https://www.nrb.org.np/forex/" target="_blank" rel="noopener">${esc(t('nrb'))}</a>` : none;
  const c = $('l_c').value || 'USD'; $('l_c').innerHTML = (f?.rates || []).map(r => `<option>${r[0]}</option>`).join(''); $('l_c').value = f?.rates.some(r => r[0] === c) ? c : f?.rates[0]?.[0] || '';
  const old = lv && iso(lv.at) !== iso(Date.now()); if (!lvBusy) $('l_at').textContent = lv ? t('asof').replace('{x}', isoText(iso(lv.at)) + ', ' + clock(lv.at, 'Asia/Kathmandu')) + '. ' + (old ? t('stale') : lv.ai ? t('webnote') : '') : '';
  $('l_s').innerHTML = SITES.map(([n, u]) => `<a href="${u}" target="_blank" rel="noopener">${n}</a>`).join(''); calc(); findNews();
}
const curName = c => { try { return new Intl.DisplayNames([lang === 'rn' ? 'en' : lang], { type: 'currency' }).of(c); } catch { return ''; } };
function calc() { const r = lv?.fx?.rates.find(x => x[0] === $('l_c').value), a = parseFloat($('l_a').value.replace(/,/g, '')); $('l_o').textContent = r && a > 0 ? `${DEVA_L() ? 'रु' : 'Rs'} ${money(a * r[2] / r[1], 2)}, ${t('inrs')}` : ''; }
function findNews() { const ne = DEVA_L() || lang === 'rn', q = $('l_q').value.trim(), h = ne ? 'hl=ne&gl=NP&ceid=NP:ne' : 'hl=en-IN&gl=IN&ceid=IN:en'; $('l_g').href = 'https://news.google.com/' + (q ? 'search?q=' + encodeURIComponent(q) + '&' : '?') + h; }
$('l_a').oninput = $('l_c').onchange = calc; $('l_q').oninput = findNews; $('l_q').onkeydown = e => { if (e.key === 'Enter') $('l_g').click(); }; $('l_r').onclick = () => loadLive(true);

// ---------- birth form ----------
function months() {
  const m = $('f_m').value || '1', d = $('f_d').value || '1'; $('cal').querySelectorAll('button').forEach(b => b.setAttribute('aria-pressed', b.dataset.c === cal));
  $('f_m').innerHTML = names(cal).map((n, i) => `<option value="${i + 1}">${num(i + 1)}. ${esc(n)}</option>`).join(''); $('f_m').value = m;
  const y = +$('f_y').value, mx = cal === 'bs' ? K.bsDays(y, +m) : new Date(Date.UTC(y || 2000, +m, 0)).getUTCDate();
  $('f_d').innerHTML = Array.from({ length: mx }, (_, i) => `<option value="${i + 1}">${num(i + 1)}</option>`).join(''); $('f_d').value = Math.min(+d, mx);
  $('f_y').placeholder = cal === 'bs' ? '2055' : '1998';
}
$('cal').onclick = e => { const c = e.target.dataset.c; if (!c || c === cal) return; const a = [+$('f_y').value, +$('f_m').value, +$('f_d').value], n = a[0] && (c === 'ad' ? K.bsToAd(...a) : K.adToBs(...a)); cal = c; if (n) $('f_y').value = n[0]; months(); if (n) { $('f_m').value = n[1]; months(); $('f_d').value = n[2]; } };
$('f_y').oninput = $('f_m').onchange = months; $('f_nt').onchange = () => { $('f_t').disabled = $('f_nt').checked; };
async function loadCities() { if (!cities) cities = await (await fetch('cities.json')).json(); return cities; }
$('f_c').oninput = async () => {
  city = null; const q = $('f_c').value.trim().toLowerCase(); if (q.length < 2) { $('hits').textContent = ''; return; }
  let c; try { c = await loadCities(); } catch { $('f_e').textContent = t('e_any'); return; } if (q !== $('f_c').value.trim().toLowerCase()) return;
  const a = c.filter(x => x[0].toLowerCase().startsWith(q)), b = c.filter(x => !a.includes(x) && (x[0] + ', ' + x[1]).toLowerCase().includes(q)), r = [...a, ...b].slice(0, 6);
  const ex = r.find(x => (x[0] + ', ' + x[1]).toLowerCase() === q); if (ex) { city = ex; $('hits').textContent = ''; return; }
  $('hits').innerHTML = r.map(x => `<button type="button" data-i="${c.indexOf(x)}">${esc(x[0])}, ${esc(x[1])}</button>`).join('');
};
$('hits').onclick = e => { const i = e.target.dataset.i; if (i == null) return; city = cities[i]; $('f_c').value = city[0] + ', ' + city[1]; $('hits').textContent = ''; $('f_c').dispatchEvent(new Event('change', { bubbles: true })); };
function openForm(p) {
  editing = p || {}; $('f_name').value = p?.name || ''; if (p?.ad) { const a = cal === 'bs' ? K.adToBs(...p.ad) : p.ad; if (!a) cal = 'ad'; const z = a || p.ad; $('f_y').value = z[0]; months(); $('f_m').value = z[1]; months(); $('f_d').value = z[2]; $('f_t').value = p.time || ''; $('f_nt').checked = !p.time; $('f_c').value = p.city; city = [p.city, '', p.lat, p.lon, p.tz]; } else { $('f_y').value = ''; $('f_t').value = ''; $('f_nt').checked = false; $('f_c').value = ''; city = null; }
  $('f_t').disabled = $('f_nt').checked; $('f_e').textContent = ''; kundali();
}
$('bf').onsubmit = e => {
  e.preventDefault(); const a = [+$('f_y').value, +$('f_m').value, +$('f_d').value], err = k => $('f_e').textContent = t(k);
  const ad = cal === 'bs' ? K.bsToAd(...a) : a[0] >= 1600 && a[0] <= 2200 ? a : null; if (!ad || Date.UTC(ad[0], ad[1] - 1, ad[2]) > Date.now()) return err('baddate');
  if (!$('f_nt').checked && !$('f_t').value) return err('badtime'); if (!city) return err('badcity');
  let p = editing?.id && people.find(x => x.id === editing.id); if (!p) { p = editing?.fresh || (P() && P().ad) ? null : P(); if (!p) { cur = null; p = person(); } }
  Object.assign(p, { name: $('f_name').value.trim(), ad, time: $('f_nt').checked ? null : $('f_t').value, city: city[1] ? city[0] + ', ' + city[1] : city[0], lat: city[2], lon: city[3], tz: city[4], fal: null, daily: null, chat: null });
  cur = p.id; editing = null; save(p); render(); scrollTo(0, 0);
};
$('f_x').onclick = () => { editing = null; render(); if (!P()?.ad) location.hash = 'home'; };

// ---------- kundali ----------
const CEN = [[200, 92], [100, 36], [38, 100], [92, 200], [38, 300], [100, 366], [200, 308], [300, 366], [362, 300], [308, 200], [362, 100], [300, 36]], NUMP = [[200, 182], [100, 86], [82, 105], [176, 205], [82, 305], [100, 326], [200, 230], [300, 326], [318, 305], [224, 205], [318, 105], [300, 86]];
function diagram(c) {
  const k = c.known ? chartKind : 'moon', base = k === 'lagna' ? c.asc.sign : k === 'moon' ? c.planets.Moon.sign : c.asc.nav, ab = names('abbr'), by = Array.from({ length: 12 }, () => []);
  GR.forEach((g, i) => by[((k === 'nav' ? c.planets[g].nav : c.planets[g].sign) - base + 12) % 12].push(ab[i] + (c.planets[g].retro && i < 7 ? '*' : '')));
  return `<svg id="dia" viewBox="0 0 400 400" role="img" aria-label="${esc(t('kundali'))}"><path d="M2 2H398V398H2ZM2 2 398 398M398 2 2 398M200 2 398 200 200 398 2 200Z"/>${by.map((a, h) => { const w = [2, 4, 8, 10].includes(h) ? 1 : 3, L = []; for (let i = 0; i < a.length; i += w) L.push(a.slice(i, i + w).join(' ')); return `<text class="n" x="${NUMP[h][0]}" y="${NUMP[h][1]}">${num((base + h) % 12 + 1)}</text>` + L.map((s, i) => `<text x="${CEN[h][0]}" y="${CEN[h][1] + 6 + (i - (L.length - 1) / 2) * 19}">${s}</text>`).join(''); }).join('')}</svg>`;
}
function kundali() {
  const p = P(), form = !!editing || !p?.ad; $('bf').hidden = !form; $('kv').hidden = form; if (form) { $('kv').textContent = ''; return; }
  const c = K.chart(p), M = c.planets.Moon, R = names('rashi'), now = Date.now(), N = names('nak'), ak = ['ne', 'hi'].includes(lang) ? AKSHAR : AKSHAR_L;
  const m = c.dashas.find(d => now >= d.start && now < d.end), s = m?.sub.find(d => now >= d.start && now < d.end), ss = K.sadeSati(M.sign, now), card = (k, v, n) => `<div><span>${esc(t(k))}</span><b>${esc(v)}</b><span>${esc(n || '')}</span></div>`, bs = K.adToBs(...p.ad), st = g => [c.planets[g].state && t(c.planets[g].state), c.planets[g].retro && GR.indexOf(g) < 7 && t('retro')].filter(Boolean).join(', ');
  const kinds = c.known ? [['lagna', 'lagna'], ['moon', 'chandra'], ['nav', 'navamsa']] : [['moon', 'chandra']];
  $('kv').innerHTML = `<section><h1>${esc(p.name)}</h1><p>${esc([bs && bsText(bs) + ' B.S.', adText(p.ad), p.time && num(p.time), p.city].filter(Boolean).join(', '))}</p><div class="big">${card('rashi', R[M.sign], gname(K.LORD[M.sign]))}${card('nak', N[M.nak], t('pada') + ' ' + num(M.pada))}${c.asc ? card('lagna', R[c.asc.sign], num(c.asc.deg.toFixed(1)) + '°') : ''}${m ? card('nowdasha', gname(m.lord) + ' / ' + gname(s.lord), till(s.end)) : ''}${card('syll', ak[M.nak * 4 + M.pada - 1])}</div>${c.known ? '' : `<p class="mute">${esc(t('notimewarn'))}</p>`}${c.moonSure ? '' : `<p class="mute">${esc(t('moonwarn'))}</p>`}</section>
<button class="go" data-go="reading">${esc(t('seefuture'))}</button>
<section><div class="seg" id="ck">${kinds.map(([k, w]) => `<button data-k="${k}" aria-pressed="${k === (c.known ? chartKind : 'moon')}">${esc(t(w))}</button>`).join('')}</div><div id="dw">${diagram(c)}</div><p class="mute">${GR.map((g, i) => names('abbr')[i] + ' ' + esc(gname(g))).join(', ')}. * ${esc(t('retro'))}</p></section>
<section><h2>${esc(t('planets'))}</h2><table><thead><tr><th>${esc(t('graha'))}<th>${esc(t('sign'))}<th>${esc(t('ansha'))}<th>${esc(t('bhav'))}</tr></thead><tbody>${GR.map(g => `<tr><td><b>${esc(gname(g))}</b>${st(g) ? '<br><span class="mute">' + esc(st(g)) + '</span>' : ''}<td>${esc(R[c.planets[g].sign])}<br><span class="mute">${esc(N[c.planets[g].nak])} ${num(c.planets[g].pada)}</span><td>${num(Math.floor(c.planets[g].deg) + '°' + String(Math.floor(c.planets[g].deg % 1 * 60)).padStart(2, '0') + '′')}<td>${num(c.planets[g].house)}</tr>`).join('')}</tbody></table></section>
<section><h2>${esc(t('dasha'))}</h2><div>${c.dashas.map(d => `<details${d === m ? ' open' : ''}><summary><span${d === m ? ' class="now"' : ''}>${esc(gname(d.lord))}</span> ${esc(monthYear(Math.max(d.start, c.ms)))} – ${esc(monthYear(d.end))}</summary><table>${d.sub.filter(x => x.end > c.ms).map(x => `<tr><td><span${x === s ? ' class="now"' : ''}>${esc(gname(x.lord))}</span><td>${esc(till(x.end))}</tr>`).join('')}</table></details>`).join('')}</div></section>
<section><h2>${esc(t('yogs'))}</h2><p>${esc(c.yogas.length ? c.yogas.map(y => names('yg')[LATIN.yg.toLowerCase().replace('-', '').split(',').indexOf(y)]).join(', ') : t('noyog'))}</p><dl><dt>${esc(t('manglik'))}</dt><dd>${esc(t(c.manglik ? 'yes' : 'no'))}</dd><dt>${esc(t('sade'))}</dt><dd>${ss ? esc(t('yes') + ', ' + t('phase') + ' ') + num(ss) : esc(t('no'))}</dd><dt>${esc(t('tithi'))}</dt><dd>${esc(tithiText(c.panchang.tithi))}</dd><dt>${esc(t('yoga'))}</dt><dd>${esc(names('yoga')[c.panchang.yoga])}</dd><dt>${esc(t('karana'))}</dt><dd>${esc(names('karana')[c.panchang.karana])}</dd><dt>${esc(t('vara'))}</dt><dd>${esc(names('day')[c.panchang.weekday])}</dd></dl><p class="mute">${esc(t('mangnote'))}</p></section>
<div class="row"><button class="go" data-go="${p.palm?.left || p.palm?.right ? 'reading' : 'hand'}">${esc(t(p.palm?.left || p.palm?.right ? 'tell' : 'next1'))}</button><button id="k_e">${esc(t('edit'))}</button></div>`;
  $('k_e').onclick = () => { openForm(p); scrollTo(0, 0); };
  $('ck').onclick = e => { if (!e.target.dataset.k) return; chartKind = e.target.dataset.k; $('dw').innerHTML = diagram(c); $('ck').querySelectorAll('button').forEach(b => b.setAttribute('aria-pressed', b.dataset.k === chartKind)); };
}

// ---------- palm ----------
$('side').onclick = e => { if (e.target.dataset.s) { side = e.target.dataset.s; $('h_e').textContent = ''; hand(); } };
$('cam').onchange = $('file').onchange = async e => {
  const f = e.target.files[0]; e.target.value = ''; if (!f) return; $('h_e').textContent = ''; const s = side;
  try {
    const u = URL.createObjectURL(f), im = new Image(); im.src = u; await im.decode(); const k = Math.min(1, 1400 / Math.max(im.naturalWidth, im.naturalHeight)), c = document.createElement('canvas'); c.width = im.naturalWidth * k; c.height = im.naturalHeight * k; c.getContext('2d').drawImage(im, 0, 0, c.width, c.height); URL.revokeObjectURL(u);
    const blob = await new Promise(r => c.toBlob(r, 'image/jpeg', .9)); if (!blob) throw 0; photos[s] = { blob, url: URL.createObjectURL(blob), fresh: true }; hand();
  } catch { $('h_e').textContent = t('e_img'); }
};
$('again').onclick = () => $('file').click();
const LINES = HTPrompts.LINES, MOUNTS = HTPrompts.MOUNTS;
$('scanBtn').onclick = async () => {
  const s = side, ph = photos[s], b = $('scanBtn'); b.disabled = true; b.textContent = t('think'); $('h_e').textContent = '';
  try {
    allow('palm');
    const r = await ai('palm', { side: s }, { json: true, images: [ph.blob], cache: false });
    if (!r?.hand) $('h_e').textContent = t('nothand');
    else {
      const ok = (v, a, d) => a.includes(v) ? v : d, L = Array.isArray(r.lines) ? r.lines : [], M = Array.isArray(r.mounts) ? r.mounts : [], p = person();
      p.palm[s] = { quality: ok(r.quality, ['good', 'poor'], 'poor'), shape: ok(r.shape, ['earth', 'air', 'water', 'fire'], 'unclear'),
        lines: LINES.map(id => { const l = L.find(x => x?.id === id), q = (Array.isArray(l?.points) ? l.points : []).filter(a => Array.isArray(a) && a.length > 1 && a.every(n => n >= 0 && n <= 1)).slice(0, 12).map(a => ({ x: +(+a[0]).toFixed(3), y: +(+a[1]).toFixed(3) })); return { id, seen: l?.seen === true, points: q, look: String(l?.look || '').slice(0, 300) }; }),
        mounts: MOUNTS.map(id => ({ id, level: ok(M.find(x => x?.id === id)?.level, ['full', 'medium', 'flat'], 'unclear') })) };
      p.fal = null; ph.fresh = false; save(p); used('palm');
    }
  } catch (e) { $('h_e').textContent = errText(e); }
  b.disabled = false; b.textContent = t('look'); if (side === s) hand(); kundali(); reading();
};
function hand() {
  $('side').querySelectorAll('button').forEach(b => b.setAttribute('aria-pressed', b.dataset.s === side));
  const ph = photos[side], h = P()?.palm?.[side]; $('pick').hidden = $('camb').hidden = !!ph; $('picBox').style.display = ph ? 'grid' : 'none'; $('picBox').hidden = !ph;
  if (ph) { $('pic').innerHTML = `<img src="${ph.url}" alt="${esc(t('handh'))}">` + (h && !ph.fresh ? `<svg viewBox="0 0 1 1" preserveAspectRatio="none" aria-hidden="true">${h.lines.filter(l => l.seen && l.points.length > 1).map(l => { const q = l.points.map(a => a.x + ',' + a.y).join(' '); return `<polyline points="${q}" style="stroke:#0008;stroke-width:7"/><polyline points="${q}" style="stroke:${COL[l.id]}"/>`; }).join('')}</svg>` : ''); $('scanBtn').hidden = !ph.fresh || !cfg.palm; }
  if (!h || ph?.fresh) { $('hv').textContent = ''; return; }
  $('hv').innerHTML = `<section><h2>${esc(t('lines'))}: ${esc(t(side))}</h2>${h.quality === 'poor' ? `<p class="mute">${esc(t('poor'))}</p>` : ''}<div>${h.lines.map(l => `<div class="ln"><i style="background:${COL[l.id]}"></i><b>${esc(t(l.id))}</b><p dir="auto"${l.seen ? '' : ' class="mute"'}>${esc(l.seen ? l.look : t('unseen'))}</p></div>`).join('')}</div>${ph ? `<p class="mute">${esc(t('approx'))}</p>` : ''}</section><section><h2>${esc(t('mounts'))}</h2><dl>${h.mounts.map(m => `<dt>${esc(gname(m.id))}</dt><dd>${esc(t(m.level))}</dd>`).join('')}</dl></section><div><button class="go" data-go="${P().ad ? 'reading' : 'kundali'}">${esc(t(P().ad ? 'tell' : 'start'))}</button></div>`;
}

// ---------- predictions by rule ----------
const put = (k, o) => t(k).replace(/\{(\w)\}/g, (_, x) => o[x] ?? '').replace(/\s+([.,।])/g, '$1').trim(), AN = { nature: 'nature', study: 'a_study', work: 'a_work', money: 'money', love: 'a_love', home: 'a_home', fortune: 'a_fortune', abroad: 'a_abroad' };
const whyText = w => { const s = w.st ? t(w.st) : ''; return w.k === 'lord' ? put('y_lord', { h: num(w.h), g: gname(w.g), r: names('rashi')[w.sign], b: num(w.b), s: s && '(' + s + ')' }) : w.k === 'occ' ? put('y_occ', { h: num(w.h), g: w.gs.map(gname).join(', ') }) : w.k === 'kar' ? put('y_kar', { g: gname(w.g), s }) : put('y_' + w.k, { h: num(w.h) }); };
function palmText(h, id) { const q = Bhavishya.palm(h, id); return !q ? '' : q.line ? put(q.yes ? 'p_line' : 'p_noline', { l: t(q.line), x: q.look }) : put('p_mount', { l: gname(q.mount), x: t(q.level) }); }
function bhav(p, h) {
  if (!p?.ad) { $('bh').textContent = ''; return; }
  const c = K.chart(p), now = Date.now(), f = Bhavishya.read(c, now), kid = now - c.ms < 18 * 31557600000, tag = v => `<span class="tag ${v}">${esc(t('v_' + v))}</span>`, cap = s => s.charAt(0).toUpperCase() + s.slice(1);
  const open = new Set([...$('bh').querySelectorAll('details[open]')].map(d => d.dataset.a));
  $('bh').innerHTML = `<section><div class="big"><div><span>${esc(t('f_lagna'))} (${esc(t(c.known ? 'lagna' : 'chandra').split(' (')[0])}: ${esc(names('rashi')[f.lagna])})</span><p style="font-weight:600">${esc(cap(t('l' + f.lagna)))}</p></div>${kid ? '' : `<div><span>${esc(t('f_job'))} (${esc(gname(f.job))})</span><p style="font-weight:600">${esc(cap(t('j_' + f.job)))}</p></div>`}</div>${c.known ? '' : `<p class="mute">${esc(t('notimewarn'))}</p>`}${c.moonSure ? '' : `<p class="mute">${esc(t('moonwarn'))}</p>`}</section>
<section><h2>${esc(t('f_head'))}</h2><p class="mute">${esc(t('f_note'))}</p><div>${f.areas.filter(a => !(kid && a.id === 'love')).map(a => { const q = Bhavishya.palm(h, a.id), same = q && a.v !== 'mixed' && !(q.line && !q.yes) && q.level !== 'unclear' ? (a.v === 'strong') === q.yes : null; return `<div class="ar"><div><h3>${esc(t(AN[a.id]))}</h3>${tag(a.v)}</div><p>${esc(t(a.id + '_' + a.v))}</p>${same === null ? '' : `<p class="mute">${esc(t(same ? 'agree2' : 'differ2'))}</p>`}<details data-a="${a.id}"${open.has(a.id) ? ' open' : ''}><summary>${esc(t('whyq'))}</summary><ul>${a.why.map(w => `<li>${esc(whyText(w))}</li>`).join('')}${q ? `<li dir="auto">${esc(palmText(h, a.id))}</li>` : ''}</ul></details></div>`; }).join('')}</div></section>
<section><h2>${esc(t('f_time'))}</h2><p class="mute">${esc(t('f_timen'))}</p><div>${f.periods.map((x, i) => `<div class="ar"><div><h3>${esc(monthYear(Math.max(x.start, i ? 0 : now)))} – ${esc(monthYear(x.end))}</h3>${tag(x.v)}</div><p>${esc(t('t_' + x.v))}</p><p><span class="mute">${esc(t('theme'))}:</span> ${esc(x.themes.filter(n => !(kid && n === 7)).map(n => t('h' + n)).join(', '))}</p><p class="mute">${esc(gname(x.maha))} / ${esc(gname(x.lord))}</p></div>`).join('')}</div></section>
<section><h2>${esc(t('f_go'))}</h2><div>${f.transits.map(x => `<div class="ar"><div><b>${esc(put('go_line', { g: gname(x.g), r: names('rashi')[x.sign], h: num(x.h) }))}</b><span class="tag ${x.good ? 'strong' : ''}">${esc(t(x.good ? 'go_good' : 'go_slow'))}</span></div><p class="mute">${esc(till(x.until))}</p></div>`).join('')}</div></section>`;
}

// ---------- reading ----------
function reading() {
  const p = P(), h = p?.palm?.right || p?.palm?.left, has = !!(p?.ad || h); $('r_need').hidden = $('r_make').hidden = has; $('r_make').hidden = has; $('r_sec').hidden = !has; $('askBox').hidden = !has || !cfg.ask; $('cmp').hidden = !(p?.ad && h); $('r_who').hidden = !has; $('r_add').hidden = !has || (p.ad && h); bhav(p, h);
  if (!has) return;
  $('r_who').textContent = [p.name, [p.ad && t('kundali'), p.palm?.left && t('left'), p.palm?.right && t('right')].filter(Boolean).join(' + ')].filter(Boolean).join(': ');
  $('r_add').innerHTML = p.ad ? `<button class="gold" data-go="hand">${esc(t('addpalm'))}</button>` : `<button class="gold" data-go="kundali">${esc(t('addchart'))}</button>`;
  const minor = p.ad && (Date.now() - Date.UTC(...[p.ad[0], p.ad[1] - 1, p.ad[2]])) / 31557600000 < 18, tp = TOP.filter(k => !(minor && k === 'love')); if (!tp.includes(topic)) topic = 'all';
  $('topics').innerHTML = tp.map(k => `<button data-k="${k}" aria-pressed="${k === topic}">${esc(t(k))}</button>`).join('');
  if (!ctl) { const f = p.fal?.[topic]; if (f) fal($('r_out'), f); else $('r_out').textContent = ''; $('r_tools').hidden = !f; $('r_btn').textContent = t(f ? 'again' : 'tell'); $('r_btn').hidden = !cfg.read; }
  if (!$('cmp').hidden) {
    const c = K.chart(p), sc = g => { const s = c.planets[g].state; return s === 'exalted' || s === 'own' ? 1 : s === 'debilitated' ? -1 : 0; };
    $('cmp').innerHTML = `<h2>${esc(t('comb'))}</h2><p>${esc(t('combnote'))}</p><table><thead><tr><th>${esc(t('graha'))}<th>${esc(t('hand'))}<th>${esc(t('kundali'))}<th></tr></thead><tbody>${h.mounts.map(m => { const k = sc(m.id), v = { full: 1, medium: 0, flat: -1 }[m.level], q = v === undefined ? 'unclear' : k === 0 || v === 0 ? 'neutral' : k !== v ? 'mixed' : k > 0 ? 'both' : 'bothw', x = c.planets[m.id]; return `<tr><td><b>${esc(gname(m.id))}</b><td>${esc(t(m.level))}<td>${esc(names('rashi')[x.sign])}${x.state ? ', ' + esc(t(x.state)) : ''}<br><span class="mute">${esc(t('bhav'))} ${num(x.house)}</span><td>${q === 'both' ? '<span class="now">' : '<span>'}${esc(t(q))}</span></tr>`; }).join('')}</tbody></table><p class="mute">${esc(t('g3'))}</p>`;
  }
  $('chat').innerHTML = (p.chat || []).map(m => `<div class="q" dir="auto">${esc(m.q)}</div><div class="fal"></div>`).join(''); (p.chat || []).forEach((m, i) => fal($('chat').querySelectorAll('.fal')[i], m.a));
}
$('topics').onclick = e => { if (e.target.dataset.k && !ctl) { topic = e.target.dataset.k; $('r_e').textContent = ''; reading(); } };
$('r_btn').onclick = async () => {
  const p = P(), k = topic, o = $('r_out'); ctl = new AbortController(); const sig = ctl.signal; $('r_btn').disabled = true; $('r_stop').hidden = false; $('r_tools').hidden = true; $('r_e').textContent = ''; o.textContent = t('think');
  try { allow('read'); const s = await ai('read', { facts: facts(p), topic: k }, { signal: sig, onText: ({ text }) => fal(o, text) }); p.fal = { ...p.fal, [k]: s }; save(p); used('read'); }
  catch (e) { $('r_e').textContent = errText(e); }
  ctl = null; $('r_btn').disabled = false; $('r_stop').hidden = true; reading();
};
$('r_stop').onclick = () => ctl?.abort();
$('r_copy').onclick = async () => { try { await navigator.clipboard.writeText($('r_out').innerText + '\n\nHastatara. ' + t('disc')); $('r_copy').textContent = t('copied'); setTimeout(() => $('r_copy').textContent = t('copy'), 1800); } catch {} };
$('r_rep').onclick = () => { location.hash = 'me'; setTimeout(() => { $('fbt').value = t('report') + ': '; $('fbt').focus(); }, 60); };
$('askf').onsubmit = async e => {
  e.preventDefault(); const q = $('q').value.trim(), p = P(), b = $('askBtn'); if (!q || b.disabled) return; b.disabled = true; $('a_e').textContent = '';
  const qd = document.createElement('div'), ad = document.createElement('div'); qd.className = 'q'; qd.dir = 'auto'; qd.textContent = q; ad.className = 'fal'; ad.textContent = t('think'); $('chat').append(qd, ad);
  try {
    allow('ask');
    const a = await ai('ask', { facts: facts(p), chat: (p.chat || []).slice(-5), q }, { onText: ({ text }) => fal(ad, text) }); p.chat = [...(p.chat || []), { q, a }].slice(-12); $('q').value = ''; save(p); used('ask'); fal(ad, a);
  } catch (x) { qd.remove(); ad.remove(); $('a_e').textContent = errText(x); } b.disabled = false;
};

// ---------- me ----------
function me() {
  $('ppl').innerHTML = people.map(p => `<div class="row"><button data-u="${esc(p.id)}" class="${p.id === cur ? 'gold' : ''}" style="flex:1;text-align:start">${esc(p.name || t('hand'))}</button><button data-d="${esc(p.id)}">${esc(t('del'))}</button></div>`).join('');
  $('acct').textContent = window.HT ? HT.status(t) : t(db && uid ? 'acctin' : 'acctout'); $('toAdmin').hidden = !owner; if (window.HT) HT.buttons($('acctB'), $('acctE'), t);
}
const sure = b => { if (b.dataset.sure) return true; const s = b.textContent; b.dataset.sure = 1; b.textContent = t('delq'); setTimeout(() => { delete b.dataset.sure; b.textContent = s; }, 3500); return false; };
async function drop(id) { if (db && uid) await db.doc(`data/users/${uid}/${id}`).delete(); people = people.filter(p => p.id !== id); if (cur === id) { cur = people[0]?.id ?? null; photos = {}; } keep(); }
$('ppl').onclick = async e => { const { u, d } = e.target.dataset; if (u) { cur = u; photos = {}; topic = 'all'; keep(); render(); } else if (d && sure(e.target)) { try { await drop(d); } catch (x) { bar(t('e_any'), 5000); } render(); } };
$('wipe').onclick = async e => { if (!sure(e.target)) return; try { for (const p of [...people]) await drop(p.id); ls.set('use', {}); } catch { bar(t('e_any'), 5000); } render(); };
$('addP').onclick = () => { photos = {}; location.hash = 'kundali'; openForm(null); editing = { fresh: true }; kundali(); };
$('fbb').onclick = async () => { const s = $('fbt').value.trim(); if (!s) return; try { await note('feedback', o => { o.items = [...(o.items || []), { s, l: lang, d: dayKey() }].slice(-20); }); $('fbt').value = ''; $('fbm').textContent = t('thanks'); } catch { $('fbm').textContent = t('fbfail'); } };

// ---------- admin (owner only) ----------
async function adminLoad() {
  for (const k of ['palm', 'read', 'ask', 'daily', 'live']) $('ad_' + k).checked = cfg[k]; $('ad_max').value = cfg.max; $('ad_ann').value = cfg.ann; $('ad_sty').value = cfg.sty;
  try {
    const u = (await db.collection('usage').limit(1000).get()).docs.map(d => d.data()), sum = k => u.reduce((a, x) => a + (+x.c?.[k] || 0), 0), L = {}; u.forEach(x => L[x.l] = (L[x.l] || 0) + 1);
    $('ad_n').innerHTML = [['Manchhe', u.length], ['Aaja chaleko', u.reduce((a, x) => a + (x.d === dayKey() ? +x.t || 0 : 0), 0)], ['Fal', sum('read')], ['Hat', sum('palm')], ['Prasna', sum('ask')], ['Dainik fal', sum('daily')]].map(([a, b]) => `<div><span>${a}</span><b>${b}</b></div>`).join('');
    $('ad_l').innerHTML = Object.entries(L).sort((a, b) => b[1] - a[1]).slice(0, 10).map(([a, b]) => `<p>${esc(LANGS.find(l => l[0] === a)?.[1] || a)}: ${b}</p>`).join('');
    const f = (await db.collection('feedback').limit(200).get()).docs.flatMap(d => (d.data().items || []).map((x, i) => ({ ...x, id: d.id, i }))); $('ad_f').innerHTML = f.length ? f.map(d => `<div class="ln" style="grid-template-columns:1fr auto"><span><span class="mute">${esc(d.d)}</span><br>${esc(d.s)}</span><button data-f="${esc(d.id)}" data-i="${d.i}">Hatau</button></div>`).join('') : '<p class="mute">Ahile samma kehi aayeko chhaina.</p>';
  } catch { $('ad_m').textContent = 'Data load bhayena. Page pheri kholnus.'; }
}
$('ad_s').onclick = async () => { const c = { palm: $('ad_palm').checked, read: $('ad_read').checked, ask: $('ad_ask').checked, daily: $('ad_daily').checked, live: $('ad_live').checked, max: Math.max(0, parseInt($('ad_max').value) || 0), ann: $('ad_ann').value.trim(), sty: $('ad_sty').value.trim() }; try { await db.doc('config/app').set(c); cfg = c; bar(cfg.ann); render(); $('ad_m').textContent = 'Save bhayo'; } catch { $('ad_m').textContent = 'Save bhayena'; } };
$('ad_f').onclick = async e => { const id = e.target.dataset.f; if (!id || !sure(e.target)) return; try { const r = db.doc('feedback/' + id), o = JSON.parse(JSON.stringify((await r.get()).data())); o.items.splice(+e.target.dataset.i, 1); await r.set(o); adminLoad(); } catch { $('ad_m').textContent = 'Hatena'; } };

$('lang').onchange = e => setLang(e.target.value);
const first = lang; if (!IX.hasOwnProperty(first)) { extra = ls.get('i18n_' + first, null); if (!extra) lang = 'en'; }
render(); connect();
}
