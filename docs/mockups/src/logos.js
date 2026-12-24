// Logo concepts, drawn on the family grid:
//   canvas 64 x 64, tile radius 14, glyph inside 12..52, strokes 6 with round caps and joins,
//   at most two tones: {P} primary (the app's accent) and {S} secondary (white). {T} is the tile.
const L = (d, c = 'P', w = 6) => `<path d="${d}" fill="none" stroke="{${c}}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`;
const F = (d, c = 'P', o) => `<path d="${d}" fill="{${c}}"${o ? ` fill-opacity="${o}"` : ''}/>`;
const FS = (d, c = 'P', w = 3) => `<path d="${d}" fill="{${c}}" stroke="{${c}}" stroke-width="${w}" stroke-linejoin="round"/>`;
const C = (x, y, r, c = 'P') => `<circle cx="${x}" cy="${y}" r="${r}" fill="{${c}}"/>`;
const O = (x, y, r, c = 'P', w = 6) => `<circle cx="${x}" cy="${y}" r="${r}" fill="none" stroke="{${c}}" stroke-width="${w}"/>`;
const R = (x, y, w, h, r, c = 'P', o) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="{${c}}"${o ? ` fill-opacity="${o}"` : ''}/>`;

const LOGOS = {
  heimdall: [
    { id: 'bridge', name: 'Bridge', why: 'Bifröst itself: the rainbow bridge Heimdall guards, as two arcs. One sign-in that carries people across to every app.',
      g: L('M12 42 A20 20 0 0 1 52 42') + L('M23 42 A9 9 0 0 1 41 42', 'S') },
    { id: 'gate', name: 'Gate', why: 'The gate at the end of the bridge, with a keyhole. Keeps the keyhole of today\'s mark, drops the generic shield.',
      g: L('M16 49 V30 A16 16 0 0 1 48 30 V49') + C(32, 31, 4.6, 'S') + F('M29.600 33 L27.400 43.500 H36.600 L34.400 33 Z', 'S') },
    { id: 'horn', name: 'Horn', why: 'Gjallarhorn, the horn Heimdall sounds when someone approaches: the watchman rather than the wall.',
      g: FS('M11 45 C13 28 27 15 47 13 L52 27 C39 28 25 35 18 48 Z', 'P', 2) + L('M40.500 16 L44.500 27.500', 'T', 3) },
  ],
  cerberus: [
    { id: 'lock', name: 'Three-dot lock', why: 'A padlock whose three dots are both the three heads and a hidden password.',
      g: L('M22 29 V24 A10 10 0 0 1 42 24 V29') + R(14, 28, 36, 23, 7) + C(22.5, 39.5, 3.3, 'S') + C(32, 39.5, 3.3, 'S') + C(41.5, 39.5, 3.3, 'S') },
    { id: 'heads', name: 'Three heads', why: 'The hound itself, reduced to three peaks over one body, with the vault\'s keyhole.',
      g: FS('M13 48 V25 L22.500 34 L32 17 L41.500 34 L51 25 V48 Z') + C(32, 37.5, 3.8, 'T') + F('M30.200 39 L28.800 46 H35.200 L33.800 39 Z', 'T') },
    { id: 'dial', name: 'Vault dial', why: 'A vault door wheel with three handles: three guards around one secret.',
      g: O(32, 32, 12) + L('M32 15.500 V13') + L('M46.300 40.200 L48.400 41.500') + L('M17.700 40.200 L15.600 41.500') + C(32, 32, 3.6, 'S') },
  ],
  fortuna: [
    { id: 'wheel', name: 'Wheel', why: 'Rota Fortunae, the wheel the goddess turns. Finances are a cycle you steer.',
      g: O(32, 32, 18) + L('M32 32 L32.00 17.00 M32 32 L46.27 27.36 M32 32 L40.82 44.14 M32 32 L23.18 44.14 M32 32 L17.73 27.36', 'P', 4) + C(32, 32, 5.5, 'S') },
    { id: 'rise', name: 'Rising coin', why: 'A coin with a line climbing out of it: the wheel turning upward, history becoming projection.',
      g: L('M48.740 34.950 A17 17 0 1 1 34.950 15.260') + L('M24 40 L46 18', 'S', 5.5) + L('M36.500 18 H46 V27.500', 'S', 5.5) },
    { id: 'clover', name: 'Clover', why: 'Fortune at its most literal. Friendly, but it says luck more than it says finance.',
      g: C(24.5, 24.5, 9) + C(39.5, 24.5, 9) + C(24.5, 39.5, 9) + C(39.5, 39.5, 9) + C(32, 32, 3.4, 'S') },
  ],
  moneta: [
    { id: 'temple', name: 'Temple of Moneta', why: 'The temple of Juno Moneta on the Capitol was Rome\'s mint, and gave us the words money and mint. Like the bridge, the wheel and the lyre, it is the object from the name. Honest limit: it is also the usual sign for a bank, so it is clear rather than unique.',
      g: FS('M32 14 L50 25 H14 Z', 'P', 4) + L('M20.500 32 V41', 'S', 5) + L('M32 32 V41', 'S', 5) + L('M43.500 32 V41', 'S', 5) + L('M15 49 H49') },
    { id: 'split', name: 'Two sides', why: 'One coin in two halves that meet: the buyer and the seller, with Moneta in between. The most ownable of the six and the cleanest at 16 px. Honest limit: abstract, it needs the name beside it the first time.',
      g: F('M30 12 A17.500 17.500 0 0 0 30 47 Z') + F('M34 17 A17.500 17.500 0 0 1 34 52 Z', 'S') },
    { id: 'receipt', name: 'Receipt', why: 'What Moneta leaves behind every month: the bill, paid. Says billing rather than money, which is the more exact description.',
      g: FS('M18 17 a4 4 0 0 1 4 -4 h20 a4 4 0 0 1 4 4 V50 l-4.670 -4 -4.660 4 -4.670 -4 -4.670 4 -4.660 -4 -4.670 4 Z', 'P', 2) + L('M25 23 H39', 'T', 4) + L('M25 32 H34', 'T', 4) },
    { id: 'tag', name: 'Price tag', why: 'Plans and prices are what a seller sets up in Moneta. A strong, friendly outline, but it says shop more than it says payment.',
      g: `<g transform="translate(3.500 -3.500) rotate(45 32 32)">` + FS('M32 13 L43 24 V49 a2 2 0 0 1 -2 2 H23 a2 2 0 0 1 -2 -2 V24 Z', 'P', 4) + C(32, 25, 3.8, 'T') + `</g>` },
    { id: 'currency', name: 'Any currency', why: 'The sign that stands for any currency (¤): Moneta charges in reais and in dollars. Unusual and exact, though few people know the sign.',
      g: O(32, 32, 11) + L('M20.300 20.300 L15.500 15.500 M43.700 20.300 L48.500 15.500 M20.300 43.700 L15.500 48.500 M43.700 43.700 L48.500 48.500') },
    { id: 'arch', name: 'Arcade', why: 'Two arches of the mint that also read as a small m. Warm and simple, but it is a third letter M beside Maestro and Mosaic.',
      g: L('M14 48 V30 A9 9 0 0 1 32 30 V48 M32 30 A9 9 0 0 1 50 30 V48') },
  ],
  orpheus: [
    { id: 'lyre', name: 'Lyre', why: 'Today\'s idea, redrawn: the lyre whose strings are sound bars, now three bold bars instead of five thin ones.',
      g: L('M19 15 C13 27 15 45 32 46 C49 45 51 27 45 15') + L('M24 38.500 V30', 'S', 4.5) + L('M32 39.500 V21', 'S', 4.5) + L('M40 38.500 V27', 'S', 4.5) },
    { id: 'obars', name: 'Sounding O', why: 'The O of Orpheus with the player\'s sound bars inside. The simplest of the three at 16 px.',
      g: O(32, 32, 18) + L('M24.500 36 V28', 'S', 4.5) + L('M32 41 V23', 'S', 4.5) + L('M39.500 37 V27', 'S', 4.5) },
    { id: 'lyreplay', name: 'Lyre and play', why: 'The lyre holding a play button: instrument and player in one mark.',
      g: L('M19 15 C13 27 15 45 32 46 C49 45 51 27 45 15') + FS('M27.500 22.500 L40 30 L27.500 37.500 Z', 'S', 3) },
  ],
  alexandria: [
    { id: 'ashelf', name: 'A with a shelf', why: 'Today\'s mark, kept: the A whose crossbar is a shelf. Flattened and redrawn on the family grid.',
      g: L('M16 50 L32 14 L48 50') + L('M18 38 H46', 'S', 6) },
    { id: 'book', name: 'Open book', why: 'Unmistakably a library. The least distinctive, the most immediately read.',
      g: L('M32 21 C27 16 18 16 12 18 V45 C18 43 27 43 32 48 C37 43 46 43 52 45 V18 C46 16 37 16 32 21 Z', 'P', 5.5) + L('M32 22 V47', 'S', 4.5) },
    { id: 'pharos', name: 'Pharos', why: 'Alexandria\'s other wonder, the lighthouse: a library that surfaces what you own.',
      g: FS('M24 50 L28 27 H36 L40 50 Z', 'P', 2) + R(27, 17, 10, 8, 2, 'S') + FS('M25.500 15.500 L32 10.500 L38.500 15.500 Z', 'P', 2) + L('M22 19 L13 14', 'S', 4) + L('M42 19 L51 14', 'S', 4) + L('M19 50 H45', 'P', 5) },
  ],
  chimera: [
    { id: 'code', name: 'Code serpent', why: 'Code brackets with the Chimera\'s serpent tail where the slash would be: a developer tool that is several creatures at once.',
      g: L('M23 20 L11 32 L23 44') + L('M41 20 L53 32 L41 44') + L('M37 17 C26 24 38 40 27 47', 'S', 5.5) },
    { id: 'cube', name: 'Three-faced block', why: 'One body, three natures: a block whose three faces differ. Also reads as a toolbox.',
      g: F('M14.680 22 L32 12 L49.320 22 L32 32 Z') + F('M14.680 22 L32 32 V52 L14.680 42 Z', 'P', 0.55) + F('M32 32 L49.320 22 V42 L32 52 Z', 'S') + L('M14.680 22 L32 32 L49.320 22 M32 32 V52', 'T', 3) },
    { id: 'flame', name: 'Flame', why: 'The Chimera breathes fire. Bold and simple, but many products already use a flame.',
      g: F('M32 11 C36 20 47 24 47 37 A15 15 0 0 1 17 37 C17 31 20 26 24 22 C25 27 27 29 30 29 C29 23 30 16 32 11 Z') + F('M32 49 A6.500 6.500 0 0 1 25.500 42.500 C25.500 38.500 30 36.500 32 32 C34 36.500 38.500 38.500 38.500 42.500 A6.500 6.500 0 0 1 32 49 Z', 'S') },
  ],
  maestro: [
    { id: 'm', name: 'Baton M', why: 'Today\'s mark, kept: an M drawn in one stroke, like a conductor\'s gesture. Flattened and put on the family grid.',
      g: L('M16 46 V20 L32 40 L48 20 V46') },
    { id: 'baton', name: 'Baton', why: 'The baton and the arc it sweeps: one hand setting the tempo for many players.',
      g: L('M29.860 15.900 A33 33 0 0 1 48.100 34.140', 'P', 5) + L('M19 45 L32 32', 'S', 5.5) + C(17.5, 46.5, 5.5) },
    { id: 'nodes', name: 'Scored M', why: 'An M whose turning points are steps: the workflow itself, conducted in order.',
      g: L('M16 45 V22 L32 39 L48 22 V45', 'S', 4) + C(16, 22, 5.5) + C(48, 22, 5.5) + C(32, 39, 5.5) },
  ],
  mosaic: [
    { id: 'diamond', name: 'Tesserae', why: 'The same four pieces turned 45°, one of them lit. Still a mosaic, no longer a window.',
      g: `<g transform="rotate(45 32 32)">` + R(17.5, 17.5, 13, 13, 3, 'S') + R(33.5, 17.5, 13, 13, 3) + R(17.5, 33.5, 13, 13, 3, 'P', 0.55) + R(33.5, 33.5, 13, 13, 3) + `</g>` },
    { id: 'four', name: 'Four tiles, one hue', why: 'Today\'s mark with its four colours reduced to tones of one accent, so it follows the family rule.',
      g: R(13, 13, 17, 17, 4) + R(34, 13, 17, 17, 4, 'P', 0.6) + R(13, 34, 17, 17, 4, 'P', 0.35) + R(34, 34, 17, 17, 4, 'S') },
    { id: 'masonry', name: 'Board', why: 'Pieces of different sizes fitted together: notes, tasks and calendar on one board.',
      g: R(13, 13, 22, 14, 3.5) + R(13, 31, 22, 20, 3.5, 'P', 0.55) + R(39, 13, 12, 22, 3.5, 'S') + R(39, 39, 12, 12, 3.5) },
  ],
};

// style: 'ink' = near-black tile, accent glyph; 'colour' = accent tile, near-black glyph;
// 'mono' = glyph only, one colour.
function logoSvg(g, accent, style = 'ink', size = 64, shape = 'tile') {
  const map = style === 'colour' ? { P: '#0a0a0a', S: '#ffffff', T: accent }
    : style === 'mono' ? { P: accent, S: accent, T: 'none' }
    : { P: accent, S: '#ffffff', T: '#0a0a0a' };
  let inner = g.replace(/\{([PST])\}/g, (_, k) => map[k]);
  if (shape === 'circle') inner = `<g transform="translate(32 32) scale(.8) translate(-32 -32)">${inner}</g>`;
  const bg = style === 'mono' ? '' : shape === 'circle' ? `<circle cx="32" cy="32" r="32" fill="${map.T}"/>` : `<rect width="64" height="64" rx="14" fill="${map.T}"/>`;
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="${size}" height="${size}">${bg}${inner}</svg>`;
}
if (typeof window !== 'undefined') { window.LOGOS = LOGOS; window.logoSvg = logoSvg; }
if (typeof module !== 'undefined') module.exports = { LOGOS, logoSvg };
