// Builds one self-contained mockup page: tokens -> CSS variables, fonts inlined, and a
// WCAG contrast report over every colour pair the mockups use.
//   node build.mjs <page.html> <out.html>
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { directions, semantic, accents, onAccent } from './tokens.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const [pageFile, outFile] = process.argv.slice(2);
const FONT_DIR = process.env.FONT_DIR;

const rgb = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));
const lin = c => { c /= 255; return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4; };
const lum = h => { const [r, g, b] = rgb(h).map(lin); return 0.2126 * r + 0.7152 * g + 0.0722 * b; };
const contrast = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p); return (x + 0.05) / (y + 0.05); };
const mix = (a, b, pa) => '#' + rgb(a).map((v, i) => Math.round(v * pa + rgb(b)[i] * (1 - pa)).toString(16).padStart(2, '0')).join('');

let css = '';
const fails = [];
let checked = 0;
const need = (label, fg, bg, min) => {
  checked++;
  const c = contrast(fg, bg);
  if (c < min) fails.push(`${label}: ${fg} on ${bg} = ${c.toFixed(2)} (needs ${min})`);
};

for (const [d, dir] of Object.entries(directions)) {
  for (const t of ['light', 'dark']) {
    const k = dir[t], s = semantic[t];
    css += `.d-${d}.t-${t}{${Object.entries(k).map(([n, v]) => `--${n}:${v}`).join(';')}}\n`;
    const id = `${dir.name} ${t}`;
    const grounds = { bg: k.bg, side: k.side, surface: k.surface, raised: k.raised, hover: k.hover };
    for (const [gn, g] of Object.entries(grounds)) {
      need(`${id} text/${gn}`, k.text, g, 4.5);
      need(`${id} muted/${gn}`, k.muted, g, 4.5);
    }
    need(`${id} field border/bg`, k.fieldBd, k.bg, 3);
    need(`${id} field border/surface`, k.fieldBd, k.surface, 3);
    need(`${id} toast`, k.toastFg, k.toastBg, 4.5);
    for (const [sn, sv] of Object.entries(s)) {
      if (sn === 'onErr') { need(`${id} onErr/err`, sv, s.err, 4.5); continue; }
      need(`${id} ${sn}/bg`, sv, k.bg, 4.5);
      need(`${id} ${sn}/surface`, sv, k.surface, 4.5);
      need(`${id} ${sn}/tint`, sv, mix(sv, k.bg, 0.13), 4.5);
      need(`${id} ${sn}/tint on surface`, sv, mix(sv, k.surface, 0.12), 4.5);
    }
    for (const [an, av] of Object.entries(accents)) {
      const a = av[t];
      need(`${id} ${an} on-accent`, onAccent[t], a, 4.5);
      for (const [gn, g] of Object.entries(grounds)) need(`${id} ${an} accent/${gn}`, a, g, 4.5);
      need(`${id} ${an} accent/soft`, a, mix(a, k.bg, 0.14), 4.5);
      need(`${id} ${an} text/soft`, k.text, mix(a, k.bg, 0.14), 4.5);
    }
  }
}
for (const t of ['light', 'dark']) {
  css += `.t-${t}{${Object.entries(semantic[t]).map(([n, v]) => `--${n}:${v}`).join(';')}}\n`;
  for (const [an, av] of Object.entries(accents)) css += `.t-${t}.ac-${an}{--accent:${av[t]};--on-accent:${onAccent[t]}}\n`;
}

const font = (family, file, weight, style = 'normal') => {
  const b64 = readFileSync(join(FONT_DIR, file)).toString('base64');
  return `@font-face{font-family:'${family}';font-style:${style};font-weight:${weight};font-display:block;src:url(data:font/woff2;base64,${b64}) format('woff2')}\n`;
};
const fonts =
  font('Geist', '@fontsource-variable/geist/files/geist-latin-wght-normal.woff2', '100 900') +
  font('Inter', '@fontsource-variable/inter/files/inter-latin-wght-normal.woff2', '100 900') +
  font('Newsreader', '@fontsource-variable/newsreader/files/newsreader-latin-wght-normal.woff2', '200 800') +
  font('JetBrains Mono', '@fontsource-variable/jetbrains-mono/files/jetbrains-mono-latin-wght-normal.woff2', '100 800');

const report = fails.length
  ? `${fails.length} of ${checked} colour pairs below WCAG AA`
  : `All ${checked} colour pairs meet WCAG AA (4.5:1 text, 3:1 field borders)`;

const REPOS = join(here, '..', '..');
const dataUri = (rel, mime) => `data:${mime};base64,${readFileSync(join(REPOS, rel)).toString('base64')}`;
const current = () => ({
  heimdall: dataUri('heimdall-ui/web/favicon.svg', 'image/svg+xml'),
  alexandria: dataUri('alexandria-ui/packaging/linux/io.github.artur_rios.Alexandria.png', 'image/png'),
  orpheus: dataUri('orpheus/linux/runner/resources/app_icon.png', 'image/png'),
  maestro: dataUri('maestro/tooling/packaging/maestro.svg', 'image/svg+xml'),
  mosaic: dataUri('mosaic-ui/apps/app/public/favicon.svg', 'image/svg+xml'),
  flutter: dataUri('fortuna-ui/web/icons/Icon-192.png', 'image/png'),
});
let html = readFileSync(join(here, pageFile), 'utf8');
html = html
  .replace('/*FONTS*/', () => fonts)
  .replace('/*TOKENS*/', () => css)
  .replace('/*MOCKCSS*/', () => readFileSync(join(here, 'mock.css'), 'utf8'))
  .replace('/*SCREENS*/', () => readFileSync(join(here, 'screens.js'), 'utf8'))
  .replace('/*APPSCSS*/', () => readFileSync(join(here, 'apps.css'), 'utf8'))
  .replace('/*APPSCREENS*/', () => readFileSync(join(here, 'appscreens.js'), 'utf8'))
  .replace('/*LOGOS*/', () => readFileSync(join(here, 'logos.js'), 'utf8'))
  .replace('/*APPDATA*/', () => readFileSync(join(here, 'appdata.js'), 'utf8'))
  .replace('/*CURRENT*/', () => JSON.stringify(current()))
  .replace('<!--CONTRAST-->', () => report);
writeFileSync(outFile, html);
console.log(report);
for (const f of fails) console.log('  FAIL', f);
console.log(`wrote ${outFile} (${(html.length / 1024).toFixed(0)} KB)`);
