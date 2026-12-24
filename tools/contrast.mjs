import { contrast, mix } from './lib/color.mjs';
import { isEntryPoint, runCli } from './lib/entry.mjs';
import { loadTokens, APPS } from './lib/tokens.mjs';

const SEMANTIC = ['success', 'warning', 'error', 'info'];

export function contrastPairs(tokens) {
  const { neutral, semantic, onAccent, accent, tint, focusOverlay } = tokens.color;
  const pairs = [];
  for (const theme of ['light', 'dark']) {
    const n = neutral[theme];
    const s = semantic[theme];
    const add = (app, name, fg, bg, min) =>
      pairs.push({ theme, app, name, fg, bg, min, ratio: contrast(fg, bg) });

    for (const fg of ['text', 'muted']) {
      for (const bg of ['ground', 'background', 'surface', 'raised', 'hover', 'container']) {
        add(null, `${fg} on ${bg}`, n[fg], n[bg], 4.5);
      }
    }
    // The control parts that must reach 3:1. fieldBorder is the outline of
    // fields, checkboxes, radios and a switch's track, on the panel tones
    // below; it is not drawn on `container`. A switch's off thumb sits on its
    // `container` track and is `muted`: that pair is gated above, at 4.5:1.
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
    // The focus overlay of components that draw no ring: the text colour at
    // its opacity over the surface must stand out from that surface, and text
    // must stay readable on it. Muted text on it is not gated: it cannot pass
    // together with the 3:1.
    for (const bg of ['background', 'surface', 'ground']) {
      const overlay = mix(n.text, n[bg], focusOverlay[theme]);
      add(null, `focus overlay on ${bg}`, overlay, n[bg], 3);
      add(null, `text on focus overlay of ${bg}`, n.text, overlay, 4.5);
    }
    for (const app of APPS) {
      const a = accent[app][theme];
      for (const bg of ['background', 'surface', 'raised', 'hover', 'container']) {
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

// `node contrast.mjs [--tokens <file>]`: checks the repository's token file, or another.
if (isEntryPoint(import.meta.url)) {
  runCli('contrast', ['tokens'], ({ tokens }) => {
    const pairs = contrastPairs(loadTokens(tokens));
    const bad = failing(pairs);
    if (bad.length === 0) {
      console.log(`${pairs.length} pairs, all pass`);
      return;
    }
    for (const p of bad) {
      const who = p.app ? ` [${p.app}]` : '';
      console.log(`FAIL ${p.theme}${who} ${p.name}: ${p.fg} on ${p.bg} = ${p.ratio.toFixed(2)} (min ${p.min})`);
    }
    process.exit(1);
  });
}
