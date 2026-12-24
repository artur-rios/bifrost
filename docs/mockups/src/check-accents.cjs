const { APPS } = require('./appdata.js');
const rgb = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));
const lin = c => { c /= 255; return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4; };
const lum = h => { const [r, g, b] = rgb(h).map(lin); return 0.2126 * r + 0.7152 * g + 0.0722 * b; };
const cr = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p); return (x + 0.05) / (y + 0.05); };
const mix = (a, b, pa) => '#' + rgb(a).map((v, i) => Math.round(v * pa + rgb(b)[i] * (1 - pa)).toString(16).padStart(2, '0')).join('');
let bad = 0, n = 0;
const need = (l, f, b, m) => { n++; const c = cr(f, b); if (c < m) { bad++; console.log(`FAIL ${l}: ${f} on ${b} = ${c.toFixed(2)}`); } };
for (const [k, a] of Object.entries(APPS)) for (const o of a.accents) {
  const id = `${k}/${o.id}`;
  need(id + ' white on light', '#ffffff', o.light, 4.5);
  for (const g of ['#ffffff', '#f0f0f0', '#f6f6f6']) need(id + ' light as text', o.light, g, 4.5);
  need(id + ' light on soft', o.light, mix(o.light, '#ffffff', 0.14), 4.5);
  need(id + ' black on dark', '#0b0b0b', o.dark, 4.5);
  for (const g of ['#121212', '#1b1b1b', '#262626', '#1c1c1c', '#0a0a0a']) need(id + ' dark as text', o.dark, g, 4.5);
  need(id + ' dark on soft', o.dark, mix(o.dark, '#121212', 0.14), 4.5);
  need(id + ' error vs accent distinct?', '#000000', '#ffffff', 1);
}
console.log(`${n - bad}/${n} pass`);
