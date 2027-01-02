// Rates and headlines for the phone app, straight from the sources: Nepal Rastra Bank, the gold dealers' published price, and news sites' RSS.
(function (root) {
const un = s => s.replace(/<!\[CDATA\[([\s\S]*?)\]\]>/g, '$1').replace(/<[^>]+>/g, '').replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(+n)).replace(/&#x([\da-f]+);/gi, (_, n) => String.fromCodePoint(parseInt(n, 16))).replace(/&quot;/g, '"').replace(/&(apos|lsquo|rsquo);/g, "'").replace(/&(nbsp|hellip);/g, ' ').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&').trim();
const FEEDS = { ne: [['Onlinekhabar', 'https://www.onlinekhabar.com/feed'], ['Setopati', 'https://www.setopati.com/feed']], en: [['Onlinekhabar English', 'https://english.onlinekhabar.com/feed'], ['Nepal News', 'https://english.nepalnews.com/feed/']] };
const GOLD = 'https://nepalicalendar.rat32.com/gold-silver/', day = ms => new Date(ms + 20700000).toISOString().slice(0, 10);
const nrb = () => `https://www.nrb.org.np/api/forex/v1/rates?page=1&per_page=5&from=${day(Date.now() - 4 * 864e5)}&to=${day(Date.now())}`;
function parseFx(j) { const p = (typeof j === 'string' ? JSON.parse(j) : j)?.data?.payload?.slice().sort((a, b) => a.date < b.date ? 1 : -1)[0]; if (!p?.rates?.length) return null; return { date: p.date, rates: p.rates.map(r => [r.currency.iso3, +r.currency.unit, +r.buy, +r.sell]).filter(r => r[2] > 0 || r[3] > 0) }; }
function parseGold(html) {
  const t = un(html.replace(/<(script|style)[\s\S]*?<\/\1>/gi, ' ').replace(/<[^>]+>/g, ' ')).replace(/\s+/g, ' '), get = (n, lo, hi) => { const m = t.match(new RegExp(n + '\\s*per\\s*1\\s*tola\\s*(?:NRS|Rs\\.?|रु)\\s*([\\d,]+)', 'i')), v = m && +m[1].replace(/,/g, ''); return v > lo && v < hi ? v : null; };
  const gold = get('FINE GOLD \\(9999\\)', 5e4, 2e6), silver = get('SILVER', 300, 1e5), m = t.match(/Last Updated:\s*([A-Z][a-z]+ \d{1,2}, \d{4})/), d = m && new Date(m[1] + ' UTC');
  return gold && silver ? { date: d && !isNaN(d) ? d.toISOString().slice(0, 10) : null, gold, silver, url: GOLD } : null;
}
function parseRss(x, src) { return [...x.matchAll(/<item[\s>]([\s\S]*?)<\/item>/g)].slice(0, 20).map(m => { const g = k => un((m[1].match(new RegExp('<' + k + '[^>]*>([\\s\\S]*?)</' + k + '>')) || [])[1] || ''); return { t: g('title'), url: g('link'), src, at: Date.parse(g('pubDate')) || 0 }; }).filter(n => n.t && /^https:\/\//.test(n.url)); }
async function live(get, lang) { // get(url) -> text
  const [fx, metal, ...news] = await Promise.allSettled([get(nrb()).then(parseFx), get(GOLD).then(parseGold), ...FEEDS[lang].map(([n, u]) => get(u).then(x => parseRss(x, n)))]), ok = r => r.status === 'fulfilled' ? r.value : null;
  const lists = news.map(ok).filter(l => l?.length), mix = []; for (let i = 0; mix.length < 24 && lists.some(l => l[i]); i++) for (const l of lists) if (l[i]) mix.push(l[i]);
  return { fx: ok(fx), metal: ok(metal), news: mix, at: Date.now() };
}
root.HTLive = { live, parseFx, parseGold, parseRss, FEEDS };
})(globalThis);
