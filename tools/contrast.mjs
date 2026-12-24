import { fileURLToPath } from 'node:url';
import { contrast, mix } from './lib/color.mjs';
import { loadTokens, APPS } from './lib/tokens.mjs';

const SEMANTIC = ['success', 'warning', 'error', 'info'];

export function contrastPairs(tokens) {
  const { neutral, semantic, onAccent, accent, tint } = tokens.color;
  const pairs = [];
  for (const theme of ['light', 'dark']) {
    const n = neutral[theme];
    const s = semantic[theme];
    const add = (app, name, fg, bg, min) =>
      pairs.push({ theme, app, name, fg, bg, min, ratio: contrast(fg, bg) });

    for (const fg of ['text', 'muted']) {
      for (const bg of ['ground', 'background', 'surface', 'raised', 'hover']) {
        add(null, `${fg} on ${bg}`, n[fg], n[bg], 4.5);
      }
    }
    for (const bg of ['background', 'surface', 'raised']) {
      add(null, `fieldBorder on ${bg}`, n.fieldBorder, n[bg], 3);
    }
    for (const fg of SEMANTIC) {
      for (const bg of ['background', 'surface', 'raised', 'hover']) {
        add(null, `${fg} on ${bg}`, s[fg], n[bg], 4.5);
      }
      for (const bg of ['background', 'surface']) {
        add(null, `${fg} on tint of ${bg}`, s[fg], mix(s[fg], n[bg], tint), 4.5);
      }
    }
    add(null, 'onError on error', s.onError, s.error, 4.5);
    add(null, 'onInverse on inverse', n.onInverse, n.inverse, 4.5);
    for (const app of APPS) {
      const a = accent[app][theme];
      for (const bg of ['background', 'surface', 'raised', 'hover']) {
        add(app, `accent on ${bg}`, a, n[bg], 4.5);
      }
      add(app, 'accent on tint of background', a, mix(a, n.background, tint), 4.5);
      add(app, 'onAccent on accent', onAccent[theme], a, 4.5);
      add(app, 'accent on ground (focus ring)', a, n.ground, 3);
    }
  }
  return pairs;
}

export function failing(pairs) {
  return pairs.filter((p) => p.ratio < p.min);
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const pairs = contrastPairs(loadTokens());
  const bad = failing(pairs);
  if (bad.length === 0) {
    console.log(`${pairs.length} pairs, all pass`);
  } else {
    for (const p of bad) {
      const who = p.app ? ` [${p.app}]` : '';
      console.log(`FAIL ${p.theme}${who} ${p.name}: ${p.fg} on ${p.bg} = ${p.ratio.toFixed(2)} (min ${p.min})`);
    }
    process.exit(1);
  }
}
