// Turns src/ (the same page as the web version) into the phone app's page, and gives the server its copy of the prompts and words.
import { readFileSync as rd, writeFileSync as wr, mkdirSync, cpSync, rmSync } from 'node:fs';
import { build } from 'esbuild';
const cfg = JSON.parse(rd('hastatara.config.json', 'utf8')); let s = rd('src/index.html', 'utf8');
const swap = (a, b) => { if (s.split(a).length !== 2) throw Error('Expected once: ' + a.slice(0, 60)); s = s.replace(a, () => b); };
s = s.replace(/<link rel="stylesheet" href="https:\/\/fonts[^>]*>/, '<link rel="stylesheet" href="fonts.css">').replace(/<claude-share[^>]*><\/claude-share>/, '').replace(/<meta name="claude:search"[^>]*>\n/, '');
swap('width=device-width,initial-scale=1', 'width=device-width,initial-scale=1,viewport-fit=cover');
swap('</head>', '<style>.top{padding-top:env(safe-area-inset-top);position:sticky;top:0;z-index:6}nav{padding-bottom:env(safe-area-inset-bottom)}body{padding-bottom:calc(84px + env(safe-area-inset-bottom));-webkit-tap-highlight-color:transparent}</style></head>');
swap('<script src="app.js"></script>', '<script src="live.js"></script><script src="bridge.js"></script><script src="app.js"></script>');
s = s.replace(/<script type="module">const h=self\.claude[\s\S]*?<\/script>/, ''); // only the claude.ai page needs this
rmSync('www', { recursive: true, force: true }); mkdirSync('www/files', { recursive: true });
for (const f of ['app.js', 'strings.js', 'kundali.js', 'bhavishya.js', 'prompts.js', 'live.js', 'astronomy.js', 'cities.json']) cpSync('src/' + f, 'www/' + f);
let css = '';
for (const [p, ws] of [['mukta', [400, 600, 700]], ['rozha-one', [400]]]) for (const w of ws) { const c = rd(`node_modules/@fontsource/${p}/${w}.css`, 'utf8').replace(/,\s*url\([^)]*\.woff\) format\(['"]woff['"]\)/g, ''); css += c; for (const [, f] of c.matchAll(/url\(\.\/files\/([^)]+)\)/g)) cpSync(`node_modules/@fontsource/${p}/files/${f}`, 'www/files/' + f); }
wr('www/fonts.css', css); wr('www/index.html', s);
await build({ entryPoints: ['src/bridge.js'], bundle: true, minify: true, format: 'iife', target: 'es2020', outfile: 'www/bridge.js', logLevel: 'warning' });
cpSync('src/prompts.js', 'functions/prompts.js');
const words = new Function(rd('src/strings.js', 'utf8') + ';return {W,LATIN,LANGS}')();
wr('functions/words.json', JSON.stringify({ base: Object.fromEntries(Object.entries(words.W).map(([k, v]) => [k, v[3]])), names: { graha: words.LATIN.grahaEn.split(','), rashi: words.LATIN.rashiEn.split(','), day: words.LATIN.dayEn.split(','), ad: words.LATIN.ad.split(',') }, langs: Object.fromEntries(words.LANGS.map(l => [l[0], l[2]])) }));
const plist = 'ios/App/App/Info.plist', id = cfg.googleIosClientId.replace(/\.apps\.googleusercontent\.com$/, '') || 'not-set';
wr(plist, rd(plist, 'utf8').replace(/com\.googleusercontent\.apps\.[\w-]+/, 'com.googleusercontent.apps.' + id));
console.log('App page ready. Sign-in is ' + (cfg.firebase && cfg.googleWebClientId ? 'on.' : 'off until hastatara.config.json is filled.'));
