// Hastatara predictions by rule, from the chart alone. Nothing here is written by AI.
// Houses, lords, yogakaraka and dasha rules: Brihat Parashara Hora Shastra. Transits from the Moon and livelihood from the 10th: Phaladeepika.
// The points below are this app's own way of adding those rules up; they are not in any text.
(function (root) {
const K = root.Kundali, KK = [1, 4, 5, 7, 9, 10], TRI = [1, 5, 9], DUS = [6, 8, 12], GOOD = ['Jupiter', 'Venus', 'Mercury'], BADP = ['Sun', 'Mars', 'Saturn', 'Rahu', 'Ketu'];
// area: houses read, natural significator, palm line or mount read beside it
const AREAS = { nature: { h: [1], k: 'Moon', line: 'life' }, study: { h: [5, 4], k: 'Mercury', line: 'head' }, work: { h: [10], k: 'Saturn', line: 'fate' }, money: { h: [2, 11], k: 'Jupiter', mount: 'Mercury' }, love: { h: [7], k: 'Venus', line: 'heart' }, home: { h: [4], k: 'Moon', mount: 'Moon' }, fortune: { h: [9], k: 'Jupiter', line: 'sun' }, abroad: { h: [12, 9], k: 'Rahu', mount: 'Moon' } };
const sign = (c, h) => (c.base + h - 1) % 12, lord = (c, h) => K.LORD[sign(c, h)], rules = (c, g) => [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12].filter(h => lord(c, h) === g), gap = (a, b) => (b - a + 12) % 12 + 1;
const looks = (c, g, h, n) => n.includes(gap(c.planets[g].house - 1, h - 1)), dig = p => p.state === 'exalted' || p.state === 'own' ? 1 : p.state === 'debilitated' ? -1 : 0;
function benefics(c) { return c.panchang.tithi < 15 ? [...GOOD, 'Moon'] : GOOD; } // the waxing Moon counts as benefic
function area(c, id) {
  const A = AREAS[id], why = []; let s = 0;
  A.h.forEach((h, n) => {
    const w = n ? .5 : 1, L = lord(c, h), p = c.planets[L], ben = benefics(c); let x = 2 * dig(p);
    if (KK.includes(p.house) || p.house === 11 || p.house === 2) x++; else if (DUS.includes(p.house) && !rules(c, L).includes(p.house)) x--;
    why.push({ k: 'lord', h, g: L, sign: p.sign, b: p.house, st: p.state });
    const occ = Object.keys(c.planets).filter(g => c.planets[g].house === h && g !== L); if (occ.length) { why.push({ k: 'occ', h, gs: occ }); for (const g of occ) x += dig(c.planets[g]) + (ben.includes(g) ? 1 : BADP.includes(g) ? ([3, 6, 10, 11].includes(h) ? 1 : id === 'abroad' ? 0 : -1) : 0); }
    if (L !== 'Jupiter' && looks(c, 'Jupiter', h, [5, 7, 9])) { x++; why.push({ k: 'jup', h }); }
    if (L !== 'Saturn' && looks(c, 'Saturn', h, [3, 7, 10])) { x--; why.push({ k: 'sat', h }); }
    s += w * x;
  });
  const kp = c.planets[A.k]; if (kp.state && !why.some(w => w.k === 'lord' && w.g === A.k)) { s += dig(kp); why.push({ k: 'kar', g: A.k, st: kp.state }); }
  return { id, v: s >= 2 ? 'strong' : s <= -1 ? 'effort' : 'mixed', s, why };
}
// What the palm adds: true, false, or null when it was not read.
function palm(h, id) {
  if (!h) return null; const A = AREAS[id]; if (A.line) { const l = h.lines.find(x => x.id === A.line); return { line: A.line, yes: l.seen, look: l.look }; }
  const m = h.mounts.find(x => x.id === A.mount); return { mount: A.mount, yes: m.level === 'full', level: m.level };
}
function tone(c, g, maha) {
  const p = c.planets[g], own = /Rahu|Ketu/.test(g) ? [] : rules(c, g); let s = dig(p);
  const tri = own.some(h => TRI.includes(h)), ken = own.some(h => [4, 7, 10].includes(h)); if (tri) s += ken ? 2 : 1; else if (own.some(h => [3, 6, 11, 8, 12].includes(h))) s--;
  if (/Rahu|Ketu/.test(g) ? [3, 6, 10, 11, ...TRI].includes(p.house) : KK.includes(p.house)) s++; else if (DUS.includes(p.house) && !own.includes(p.house)) s--;
  if (maha !== g && DUS.includes(gap(c.planets[maha].house - 1, p.house - 1))) s--;
  return s >= 2 ? 'strong' : s <= -1 ? 'effort' : 'mixed';
}
function periods(c, now, n) {
  const out = []; for (const m of c.dashas) for (const a of m.sub) if (a.end > now && out.length < n) {
    const g = a.lord, p = c.planets[g], own = /Rahu|Ketu/.test(g) ? rules(c, K.LORD[p.sign]) : rules(c, g);
    out.push({ maha: m.lord, lord: g, start: a.start, end: a.end, house: p.house, themes: [...new Set([p.house, ...own])].slice(0, 3), v: tone(c, g, m.lord) });
  }
  return out;
}
const FAV = { Jupiter: [2, 5, 7, 9, 11], Saturn: [3, 6, 11], Rahu: [3, 6, 11] };
function transits(c, now) {
  const g = K.gochar(now); return Object.keys(FAV).map(n => { let t = now; while (t < now + 1100 * 864e5 && K.gochar(t)[n] === g[n]) t += 4 * 864e5; const h = gap(c.planets.Moon.sign, g[n]); return { g: n, sign: g[n], h, good: FAV[n].includes(h), until: t }; });
}
function read(c, now = Date.now()) { return { areas: Object.keys(AREAS).map(id => area(c, id)), periods: periods(c, now, 6), transits: transits(c, now), lagna: c.base, job: lord(c, 10) }; }
root.Bhavishya = { read, palm, AREAS, rules, lord };
})(globalThis);
