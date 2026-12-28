import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

const DEFAULT_ROOT = fileURLToPath(new URL('../../logos', import.meta.url));
const PLATFORMS = ['web', 'android', 'linux', 'windows', 'tauri'];
const XMLNS = 'http://www.w3.org/2000/svg';
// The circle mark keeps its symbol inside the circle: the mock's factor.
const CIRCLE_SYMBOL = 0.8;

let cached;

function read(path) {
  if (!existsSync(path)) throw new Error(`logo source missing: ${path}`);
  return readFileSync(path, 'utf8');
}

// logos.json lists the apps; each app has symbol.svg and mono.svg, and optionally symbol-small.svg.
// "notification": true asks for Android's notification icon, so the app must ship android.
// "msix": true asks for the MSIX packager's master logo, so the app must ship windows.
export function loadLogos(root = DEFAULT_ROOT) {
  const config = JSON.parse(read(join(root, 'logos.json')));
  const logos = {};
  for (const [app, entry] of Object.entries(config)) {
    const platforms = entry.platforms ?? [];
    for (const p of platforms) {
      if (!PLATFORMS.includes(p)) throw new Error(`logos.json: ${app} has the platform "${p}", expected one of ${PLATFORMS.join(', ')}`);
    }
    const notification = entry.notification === true;
    if (notification && !platforms.includes('android')) {
      throw new Error(`logos.json: ${app} asks for a notification icon, which is Android's, but does not ship android`);
    }
    const msix = entry.msix === true;
    if (msix && !platforms.includes('windows')) {
      throw new Error(`logos.json: ${app} asks for an MSIX logo, which is Windows', but does not ship windows`);
    }
    const logo = {
      platforms,
      render: entry.render === true,
      notification,
      msix,
      symbol: read(join(root, app, 'symbol.svg')).trim(),
      mono: read(join(root, app, 'mono.svg')).trim(),
    };
    const small = join(root, app, 'symbol-small.svg');
    if (existsSync(small)) logo.small = readFileSync(small, 'utf8').trim();
    logos[app] = logo;
  }
  return logos;
}

function sources(app, logos) {
  logos ??= (cached ??= loadLogos());
  if (!logos[app]) throw new Error(`no logo for app "${app}"`);
  return logos[app];
}

const inner = (svg) => svg.replace(/^<svg[^>]*>/, '').replace(/<\/svg>\s*$/, '').trim();

const num = (n) => String(+n.toFixed(4));

function scaled(content, scale) {
  if (scale === 1) return content;
  return `<g transform="translate(32 32) scale(${num(scale)}) translate(-32 -32)">${content}</g>`;
}

const document = (content) => `<svg xmlns="${XMLNS}" viewBox="0 0 64 64">${content}</svg>`;

export function symbolSvg(app, { scale = 1, logos } = {}) {
  return document(scaled(inner(sources(app, logos).symbol), scale));
}

export function monoSvg(app, { scale = 1, color = '#ffffff', logos } = {}) {
  const content = inner(sources(app, logos).mono).replace(/#ffffff/g, color);
  return document(scaled(content, scale));
}

export function markSvg(app, tokens, { shape = 'tile', scale = 1, logos } = {}) {
  const tile = tokens.color.logoTile;
  const backgrounds = {
    tile: `<rect width="64" height="64" rx="14" fill="${tile}"/>`,
    full: `<rect width="64" height="64" fill="${tile}"/>`,
    circle: `<circle cx="32" cy="32" r="32" fill="${tile}"/>`,
  };
  if (!backgrounds[shape]) throw new Error(`unknown mark shape "${shape}", expected tile, full or circle`);
  const factor = shape === 'circle' ? CIRCLE_SYMBOL : 1;
  return document(backgrounds[shape] + scaled(inner(sources(app, logos).symbol), scale * factor));
}

// Android's notification icon: a 24 dp canvas, every shape in one colour on a transparent ground (the system
// tints it), and the artwork inside the 2 dp margin, so the 12 to 52 box of the 64 grid is drawn on 2 to 22.
// It is seen at 24 dp, so it is drawn from the small symbol when the app has one, else from the mono one.
export function notificationSvg(app, { color = '#ffffff', logos } = {}) {
  const logo = sources(app, logos);
  const content = inner(logo.small ?? logo.mono).replace(/\b(fill|stroke)="(?!none")[^"]*"/g, `$1="${color}"`);
  return `<svg xmlns="${XMLNS}" viewBox="0 0 24 24"><g transform="translate(12 12) scale(0.5) translate(-32 -32)">${content}</g></svg>`;
}
