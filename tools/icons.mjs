import { existsSync, mkdirSync, readdirSync, rmSync, writeFileSync, rmdirSync, lstatSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { loadTokens, APPS } from './lib/tokens.mjs';
import { loadLogos, markSvg, symbolSvg, monoSvg, notificationSvg } from './lib/logos.mjs';
import { renderPng } from './lib/render.mjs';
import { encodeIco } from './lib/ico.mjs';
import { isEntryPoint, runCli } from './lib/entry.mjs';

const LOGOS_ROOT = fileURLToPath(new URL('../logos', import.meta.url));
const XMLNS = 'http://www.w3.org/2000/svg';

// ------------------------------------------------------------ the output table
// One declarative table: planFor lists it and the renderer draws from it.
// kind: tile (rounded tile mark), full (square full-bleed mark), maskable (full, symbol at 0.8),
// tile-svg (the tile mark's SVG text), ico (sizes), foreground / monochrome (Android layers, size of
// the 108 dp layer), adaptive-xml, background-xml, contact-sheet, notification (Android's 24 dp
// notification icon, only for an app marked "notification" in logos.json). The MSIX logo is a tile, only
// for an app marked "msix".
const DENSITIES = [
  { name: 'mdpi', legacy: 48, layer: 108, notification: 24 },
  { name: 'hdpi', legacy: 72, layer: 162, notification: 36 },
  { name: 'xhdpi', legacy: 96, layer: 216, notification: 48 },
  { name: 'xxhdpi', legacy: 144, layer: 324, notification: 72 },
  { name: 'xxxhdpi', legacy: 192, layer: 432, notification: 96 },
];
const LINUX_SIZES = [16, 24, 32, 48, 64, 128, 256, 512];
const ICO_SIZES = [16, 20, 24, 32, 40, 48, 64, 256];

export const OUTPUT_TABLE = {
  every: [
    { path: 'flutter/mark.png', kind: 'tile', size: 32 },
    { path: 'flutter/2.0x/mark.png', kind: 'tile', size: 64 },
    { path: 'flutter/3.0x/mark.png', kind: 'tile', size: 96 },
    { path: 'contact-sheet.png', kind: 'contact-sheet' },
  ],
  web: [
    { path: 'web/favicon.svg', kind: 'tile-svg' },
    { path: 'web/favicon.png', kind: 'tile', size: 32 },
    { path: 'web/favicon-16.png', kind: 'tile', size: 16 },
    { path: 'web/favicon-48.png', kind: 'tile', size: 48 },
    { path: 'web/apple-touch-icon.png', kind: 'full', size: 180 },
    { path: 'web/icons/Icon-192.png', kind: 'tile', size: 192 },
    { path: 'web/icons/Icon-512.png', kind: 'tile', size: 512 },
    { path: 'web/icons/Icon-maskable-192.png', kind: 'maskable', size: 192 },
    { path: 'web/icons/Icon-maskable-512.png', kind: 'maskable', size: 512 },
  ],
  windows: [{ path: 'windows/app_icon.ico', kind: 'ico', sizes: ICO_SIZES }],
  linux: [
    ...LINUX_SIZES.map((size) => ({ path: `linux/icon-${size}.png`, kind: 'tile', size })),
    { path: 'linux/icon.svg', kind: 'tile-svg' },
  ],
  android: [
    ...DENSITIES.flatMap(({ name, legacy, layer }) => [
      { path: `android/res/mipmap-${name}/ic_launcher.png`, kind: 'tile', size: legacy },
      { path: `android/res/mipmap-${name}/ic_launcher_foreground.png`, kind: 'foreground', size: layer },
      { path: `android/res/mipmap-${name}/ic_launcher_monochrome.png`, kind: 'monochrome', size: layer },
    ]),
    { path: 'android/res/mipmap-anydpi-v26/ic_launcher.xml', kind: 'adaptive-xml' },
    { path: 'android/res/values/ic_launcher_background.xml', kind: 'background-xml' },
    { path: 'android/play-store-512.png', kind: 'full', size: 512 },
  ],
  // The files a Tauri app's bundle names (tauri.conf.json, `bundle.icon`), for its Linux and Windows builds.
  tauri: [
    { path: 'tauri/32x32.png', kind: 'tile', size: 32 },
    { path: 'tauri/128x128.png', kind: 'tile', size: 128 },
    { path: 'tauri/128x128@2x.png', kind: 'tile', size: 256 },
    { path: 'tauri/icon.png', kind: 'tile', size: 512 },
    { path: 'tauri/icon.ico', kind: 'ico', sizes: ICO_SIZES },
  ],
};

// Not a platform: an Android app marked for it in logos.json gets it too.
export const NOTIFICATION_FILES = DENSITIES.map(({ name, notification }) => ({
  path: `android/res/drawable-${name}/ic_notification.png`,
  kind: 'notification',
  size: notification,
}));

// Not a platform either: a Windows app packaged as MSIX and marked for it in logos.json gets the one square
// master the packager derives every tile from. Its largest tile is 1240 px (310 px at 400 %), so the master is
// drawn at that size and nothing is upscaled; it is the .ico's rounded tile on a clear ground.
export const MSIX_FILES = [{ path: 'windows/msix-logo.png', kind: 'tile', size: 1240 }];

// Sizes of this many pixels and under use symbol-small.svg when the app has one.
const SMALL_MAX = 24;
const MASKABLE_SCALE = 0.8;
// The 64 canvas fills two thirds of an Android layer: the symbol stays inside the 66/108 safe zone.
const LAYER_UNITS = 108;
const LAYER_CANVAS = 72;

export function planFor(app, platforms, { notification = false, msix = false } = {}) {
  if (typeof app !== 'string' || app === '') throw new Error('planFor needs an app name');
  const plan = [...OUTPUT_TABLE.every];
  for (const p of platforms) {
    if (!(p in OUTPUT_TABLE)) throw new Error(`unknown platform "${p}"`);
    plan.push(...OUTPUT_TABLE[p]);
  }
  if (notification) {
    if (!platforms.includes('android')) throw new Error(`${app}: a notification icon needs the android platform`);
    plan.push(...NOTIFICATION_FILES);
  }
  if (msix) {
    if (!platforms.includes('windows')) throw new Error(`${app}: an msix logo needs the windows platform`);
    plan.push(...MSIX_FILES);
  }
  const seen = new Set();
  return plan.filter((f) => !seen.has(f.path) && seen.add(f.path));
}

// ------------------------------------------------------------ drawing
const inner = (svg) => svg.replace(/^<svg[^>]*>/, '').replace(/<\/svg>\s*$/, '').trim();

// The sources a size draws from: the small symbol at 24 px and under, when the app has one.
function sourcesFor(app, logos, size) {
  if (size <= SMALL_MAX && logos[app].small) return { ...logos, [app]: { ...logos[app], symbol: logos[app].small } };
  return logos;
}

function layerSvg(content) {
  return `<svg xmlns="${XMLNS}" viewBox="0 0 ${LAYER_UNITS} ${LAYER_UNITS}">${layerGroup(content)}</svg>`;
}
function layerGroup(content) {
  const offset = (LAYER_UNITS - LAYER_CANVAS) / 2;
  return `<g transform="translate(${offset} ${offset}) scale(${LAYER_CANVAS / 64})">${content}</g>`;
}

function markFor(kind, app, tokens, logos, size) {
  const l = sourcesFor(app, logos, size);
  if (kind === 'tile') return markSvg(app, tokens, { shape: 'tile', logos: l });
  if (kind === 'full') return markSvg(app, tokens, { shape: 'full', logos: l });
  if (kind === 'maskable') return markSvg(app, tokens, { shape: 'full', scale: MASKABLE_SCALE, logos: l });
  throw new Error(`no mark for kind "${kind}"`);
}

const xml = (text) => Buffer.from(text.endsWith('\n') ? text : `${text}\n`, 'utf8');

function renderFile(entry, app, tokens, logos) {
  const { kind, size } = entry;
  switch (kind) {
    case 'tile':
    case 'full':
    case 'maskable':
      return renderPng(markFor(kind, app, tokens, logos, size), size).png;
    case 'tile-svg':
      return Buffer.from(markSvg(app, tokens, { shape: 'tile', logos }), 'utf8');
    case 'foreground':
      return renderPng(layerSvg(inner(symbolSvg(app, { logos }))), size).png;
    case 'monochrome':
      return renderPng(layerSvg(inner(monoSvg(app, { logos }))), size).png;
    case 'ico':
      return encodeIco(entry.sizes.map((s) => ({ size: s, ...renderPng(markFor('tile', app, tokens, logos, s), s) })));
    case 'adaptive-xml':
      return xml(`<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>`);
    case 'background-xml':
      return xml(`<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">${tokens.color.logoTile.toUpperCase()}</color>
</resources>`);
    case 'notification':
      return renderPng(notificationSvg(app, { logos }), size).png;
    case 'contact-sheet':
      return renderPng(contactSheetSvg(app, tokens, logos), SHEET_WIDTH).png;
    default:
      throw new Error(`unknown file kind "${kind}"`);
  }
}

// ------------------------------------------------------------ sheets (one SVG each, no text)
const num = (n) => String(+n.toFixed(4));
const nest = (doc, x, y, size) => `<svg x="${x}" y="${y}" width="${size}" height="${size}" viewBox="0 0 64 64">${inner(doc)}</svg>`;
const rect = (x, y, w, h, fill) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${fill}"/>`;
const sheet = (w, h, content) => `<svg xmlns="${XMLNS}" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${content}</svg>`;

const PAD = 16;
const SHEET_SIZES = [16, 20, 24, 32, 48, 64, 128, 256];
const SHEET_ROW = 256 + 2 * PAD;
const SHEET_WIDTH = SHEET_SIZES.reduce((sum, s) => sum + s, 0) + (SHEET_SIZES.length - 1) * PAD + 2 * PAD;
const MASK_ITEM = 96; // visible diameter of every masked item
const MASK_BOX = (MASK_ITEM * LAYER_UNITS) / 72; // the 108 dp layer, drawn so the 72 dp mask is MASK_ITEM wide

// The notification icon at each density, on a light and a dark strip under the masks: white as drawn on the
// dark one, in the light theme's text colour on the light one, as the system tints it there.
const NOTIFICATION_SIZES = NOTIFICATION_FILES.map((f) => f.size);
export const NOTIFICATION_STRIP = Math.max(...NOTIFICATION_SIZES) + 2 * PAD;

function notificationStrip(app, logos, top, width, bg, color) {
  let out = rect(0, top, width, NOTIFICATION_STRIP, bg);
  const bottom = top + PAD + Math.max(...NOTIFICATION_SIZES);
  let x = PAD;
  for (const s of NOTIFICATION_SIZES) {
    out += `<svg x="${x}" y="${bottom - s}" width="${s}" height="${s}" viewBox="0 0 24 24">${inner(notificationSvg(app, { color, logos }))}</svg>`;
    x += s + PAD;
  }
  return out;
}

export function contactSheetSvg(app, tokens, logos) {
  const { light, dark } = { light: tokens.color.neutral.light.background, dark: tokens.color.neutral.dark.background };
  let out = '';
  [light, dark].forEach((bg, row) => {
    const top = row * SHEET_ROW;
    out += rect(0, top, SHEET_WIDTH, SHEET_ROW, bg);
    let x = PAD;
    for (const s of SHEET_SIZES) {
      out += nest(markFor('tile', app, tokens, logos, s), x, top + PAD + (256 - s), s);
      x += s + PAD;
    }
  });

  // Masks. The layer is 108 dp, the visible mask 72 dp: circle and squircle as the launcher cuts them.
  const k = MASK_BOX / LAYER_UNITS;
  const mid = LAYER_UNITS / 2;
  const defs = `<defs>
<clipPath id="circle64"><circle cx="32" cy="32" r="32"/></clipPath>
<clipPath id="circle108"><circle cx="${mid}" cy="${mid}" r="${LAYER_CANVAS / 2}"/></clipPath>
<clipPath id="squircle108"><rect x="${(LAYER_UNITS - LAYER_CANVAS) / 2}" y="${(LAYER_UNITS - LAYER_CANVAS) / 2}" width="${LAYER_CANVAS}" height="${LAYER_CANVAS}" rx="${LAYER_CANVAS / 3}"/></clipPath>
</defs>`;
  const symbol = inner(symbolSvg(app, { logos }));
  const mono = inner(monoSvg(app, { logos }));
  const tile = tokens.color.logoTile;
  const top = 2 * SHEET_ROW;
  const y = top + PAD;
  const place = (i) => PAD + i * (MASK_BOX + PAD);
  const layer = (i, clip, body) =>
    `<g transform="translate(${place(i)} ${y}) scale(${num(k)})" clip-path="url(#${clip})">${body}</g>`;
  const adaptive = rect(0, 0, LAYER_UNITS, LAYER_UNITS, tile) + layerGroup(symbol);
  const maskable = markSvg(app, tokens, { shape: 'full', scale: MASKABLE_SCALE, logos });
  const grey = tokens.color.neutral.light.muted;
  const items = [
    // maskable web icon in a circle: 64 canvas fitted to the circle of the 72 dp mask
    `<g transform="translate(${place(0) + (MASK_BOX - MASK_ITEM) / 2} ${y + (MASK_BOX - MASK_ITEM) / 2}) scale(${num(MASK_ITEM / 64)})" clip-path="url(#circle64)">${inner(maskable)}</g>`,
    layer(1, 'circle108', adaptive),
    layer(2, 'squircle108', adaptive),
    layer(3, 'circle108', rect(0, 0, LAYER_UNITS, LAYER_UNITS, grey) + layerGroup(mono)),
  ];
  const rowWidth = 4 * MASK_BOX + 5 * PAD;
  const width = Math.max(SHEET_WIDTH, rowWidth);
  let height = top + MASK_BOX + 2 * PAD;
  let strips = '';
  if (logos[app].notification) {
    strips += notificationStrip(app, logos, height, width, light, tokens.color.neutral.light.text);
    strips += notificationStrip(app, logos, height + NOTIFICATION_STRIP, width, dark, '#ffffff');
    height += 2 * NOTIFICATION_STRIP;
  }
  return sheet(width, height, `${defs}${rect(0, 0, width, height, light)}${out}${items.join('')}${strips}`);
}

const FAMILY_PITCH = 88;
const FAMILY_ROW = PAD + 64 + 12 + 32 + 12 + 16 + PAD;

function familySvg(tokens, logos) {
  const bgs = [tokens.color.neutral.light.background, tokens.color.neutral.dark.background];
  const width = APPS.length * FAMILY_PITCH + 2 * PAD - (FAMILY_PITCH - 64);
  let out = '';
  bgs.forEach((bg, row) => {
    const top = row * FAMILY_ROW;
    out += rect(0, top, width, FAMILY_ROW, bg);
    APPS.forEach((app, i) => {
      const cx = PAD + i * FAMILY_PITCH + 32;
      let y = top + PAD;
      for (const s of [64, 32, 16]) {
        out += nest(markFor('tile', app, tokens, logos, s), cx - s / 2, y, s);
        y += s + 12;
      }
    });
  });
  return sheet(width, bgs.length * FAMILY_ROW, out);
}

// ------------------------------------------------------------ render and write
export function renderAll({ tokens = loadTokens(), logos = loadLogos(), apps } = {}) {
  apps ??= APPS.filter((a) => logos[a]?.render);
  const files = new Map();
  for (const app of apps) {
    if (!logos[app]) throw new Error(`no logo for app "${app}"`);
    for (const entry of planFor(app, logos[app].platforms, { notification: logos[app].notification, msix: logos[app].msix })) {
      files.set(`${app}/dist/${entry.path}`, renderFile(entry, app, tokens, logos));
    }
  }
  files.set('family.png', renderPng(familySvg(tokens, logos), FAMILY_PITCH * APPS.length + 2 * PAD - (FAMILY_PITCH - 64)).png);
  return files;
}

// The paths under `dir` that are not directories. A symbolic link is listed
// as itself, never followed: it can only be stale, and removing it removes the
// link, not what it points at.
function listFiles(dir, base = dir) {
  if (!existsSync(dir)) return [];
  return readdirSync(dir, { withFileTypes: true }).flatMap((e) => {
    const p = join(dir, e.name);
    return e.isDirectory() ? listFiles(p, base) : [p.slice(base.length + 1).split('\\').join('/')];
  });
}

function pruneEmpty(dir) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    if (e.isDirectory()) pruneEmpty(join(dir, e.name));
  }
  if (readdirSync(dir).length === 0) rmdirSync(dir);
}

// Refuses a symbolic link where the clean-up would start: walking it would
// delete files outside the tree, so it is the person's to remove.
function refuseLink(path) {
  let link = false;
  try {
    link = lstatSync(path).isSymbolicLink();
  } catch {
    return;
  }
  if (link) throw new Error(`${path} is a symbolic link: remove it, the clean-up does not follow links`);
}

export function writeAll(files, root = LOGOS_ROOT) {
  const dists = new Set([...files.keys()].filter((k) => k.includes('/dist/')).map((k) => k.split('/')[0]));
  for (const app of dists) {
    refuseLink(join(root, app));
    refuseLink(join(root, app, 'dist'));
  }
  for (const app of dists) {
    const dist = join(root, app, 'dist');
    const keep = new Set([...files.keys()].filter((k) => k.startsWith(`${app}/dist/`)).map((k) => k.slice(`${app}/dist/`.length)));
    for (const rel of listFiles(dist)) if (!keep.has(rel)) rmSync(join(dist, rel));
    if (existsSync(dist)) pruneEmpty(dist);
  }
  for (const [path, bytes] of files) {
    mkdirSync(dirname(join(root, path)), { recursive: true });
    writeFileSync(join(root, path), bytes);
  }
  return dists;
}

// `node icons.mjs [--out <dir>]`: writes under logos/ by default, or under
// another directory.
function main({ out }) {
  const tokens = loadTokens();
  const logos = loadLogos();
  const files = renderAll({ tokens, logos });
  const apps = writeAll(files, out ?? LOGOS_ROOT);
  for (const app of apps) {
    const count = [...files.keys()].filter((k) => k.startsWith(`${app}/dist/`)).length;
    console.log(`${app}: ${count} files`);
  }
  console.log('family.png written');
}

if (isEntryPoint(import.meta.url)) runCli('icons', ['out'], main);
