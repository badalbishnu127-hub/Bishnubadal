// Checks that the real sources still answer and can be read: bank rates, gold, news.
import '../src/live.js';
const get = async u => { const r = await fetch(u, { headers: { 'user-agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Hastatara/1.0' } }); if (!r.ok) console.log(u, 'HTTP', r.status); return r.text(); };
let bad = 0;
for (const l of ['ne', 'en']) { const x = await HTLive.live(get, l), by = {}; x.news.forEach(n => by[n.src] = (by[n.src] || 0) + 1); console.log(l, 'USD', x.fx?.date, x.fx?.rates.find(r => r[0] === 'USD'), 'currencies', x.fx?.rates.length, '| metal', x.metal, '| news', by, x.news[0]); if (!x.fx || !x.metal || Object.keys(by).length < 2) bad = 1; }
process.exit(bad);
