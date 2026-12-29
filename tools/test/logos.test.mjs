import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { loadTokens, APPS } from '../lib/tokens.mjs';
import { loadLogos, markSvg, symbolSvg, monoSvg } from '../lib/logos.mjs';

const tokens = loadTokens();
const logos = loadLogos();
const colours = (svg) => [...svg.matchAll(/\b(?:fill|stroke)="(#[0-9a-fA-F]{3,8}|[a-z]+)"/g)].map((m) => m[1].toLowerCase()).filter((c) => c !== 'none');

function tempRoot(config, files = {}) {
  const root = mkdtempSync(join(tmpdir(), 'bifrost-logos-'));
  writeFileSync(join(root, 'logos.json'), JSON.stringify(config));
  for (const [path, text] of Object.entries(files)) {
    mkdirSync(join(root, path, '..'), { recursive: true });
    writeFileSync(join(root, path), text);
  }
  return root;
}

test('given the logo config, when loaded, then the nine apps have a symbol and a mono source', () => {
  assert.deepEqual(Object.keys(logos), APPS);
  for (const app of APPS) {
    assert.match(logos[app].symbol, /^<svg /, app);
    assert.match(logos[app].mono, /^<svg /, app);
    assert.ok(logos[app].platforms.length > 0, app);
    assert.equal(logos[app].render, ['heimdall', 'moneta', 'fortuna', 'cerberus', 'orpheus', 'alexandria', 'chimera', 'maestro'].includes(app), app);
    assert.equal(logos[app].notification, app === 'orpheus', app);
    assert.equal(logos[app].msix, ['alexandria', 'maestro'].includes(app), app);
  }
  assert.deepEqual(logos.mosaic.platforms, ['web', 'android', 'linux', 'windows', 'tauri']);
  assert.deepEqual(logos.moneta.platforms, ['web']);
});

test('given each source, when read, then it is on the 64 grid with no text, gradient, filter or image', () => {
  for (const app of APPS) {
    for (const kind of ['symbol', 'mono']) {
      const svg = logos[app][kind];
      assert.match(svg, /viewBox="0 0 64 64"/, `${app} ${kind}`);
      assert.match(svg, /xmlns="http:\/\/www\.w3\.org\/2000\/svg"/, `${app} ${kind}`);
      assert.doesNotMatch(svg, /<(text|linearGradient|radialGradient|filter|image|g|use)[\s>]/, `${app} ${kind}`);
    }
  }
});

test('given each symbol, when its colours are listed, then they are only the app accent, white and the tile colour', () => {
  for (const app of APPS) {
    const allowed = new Set([tokens.color.accent[app].dark, '#ffffff', tokens.color.logoTile]);
    const used = colours(logos[app].symbol);
    assert.ok(used.length > 0, app);
    for (const c of used) assert.ok(allowed.has(c), `${app} uses ${c}`);
    assert.ok(used.includes(tokens.color.accent[app].dark), `${app} uses its accent`);
  }
});

test('given each mono source, when its colours are listed, then there is exactly one', () => {
  for (const app of APPS) assert.equal(new Set(colours(logos[app].mono)).size, 1, app);
});

test('given cerberus mono, when read, then the three dots are holes in one evenodd body path', () => {
  assert.match(logos.cerberus.mono, /<path fill-rule="evenodd"/);
});

test('given heimdall, when the tile mark is composed, then the tile is #0a0a0a with radius 14', () => {
  const svg = markSvg('heimdall', tokens, { shape: 'tile' });
  assert.match(svg, /viewBox="0 0 64 64"/);
  assert.match(svg, /<rect width="64" height="64" rx="14" fill="#0a0a0a"\/>/);
});

test('given the tile colour changes in the tokens, when composed, then the mark follows it', () => {
  const svg = markSvg('heimdall', { ...tokens, color: { ...tokens.color, logoTile: '#123456' } }, { shape: 'tile' });
  assert.match(svg, /rx="14" fill="#123456"/);
});

test('given the full shape, when composed, then the background is a square without radius', () => {
  const svg = markSvg('moneta', tokens, { shape: 'full' });
  assert.match(svg, /<rect width="64" height="64" fill="#0a0a0a"\/>/);
  assert.doesNotMatch(svg, /rx=/);
});

test('given the circle shape, when composed, then the background is a circle and the symbol is at 80%', () => {
  const svg = markSvg('moneta', tokens, { shape: 'circle' });
  assert.match(svg, /<circle cx="32" cy="32" r="32" fill="#0a0a0a"\/>/);
  assert.match(svg, /<g transform="translate\(32 32\) scale\(0\.8\) translate\(-32 -32\)">/);
});

test('given an unknown shape or app, when composed, then it throws', () => {
  assert.throws(() => markSvg('heimdall', tokens, { shape: 'hexagon' }), /hexagon/);
  assert.throws(() => symbolSvg('nobody'), /nobody/);
});

test('given a scale, when the symbol is composed, then it is scaled about the centre', () => {
  const svg = symbolSvg('heimdall', { scale: 0.5 });
  assert.match(svg, /<g transform="translate\(32 32\) scale\(0\.5\) translate\(-32 -32\)">/);
  assert.match(svg, /viewBox="0 0 64 64"/);
  assert.doesNotMatch(symbolSvg('heimdall'), /transform/);
});

test('given a scale on the mark, when composed, then only the symbol is scaled', () => {
  const svg = markSvg('heimdall', tokens, { shape: 'tile', scale: 0.66 });
  assert.match(svg, /scale\(0\.66\)/);
  assert.match(svg, /<rect width="64" height="64" rx="14" fill="#0a0a0a"\/>/);
});

test('given a colour, when the mono symbol is composed, then it replaces the white', () => {
  const svg = monoSvg('cerberus', { color: '#336699' });
  assert.deepEqual([...new Set(colours(svg))], ['#336699']);
  assert.doesNotMatch(svg, /#ffffff/);
  assert.deepEqual([...new Set(colours(monoSvg('cerberus')))], ['#ffffff']);
});

test('given a platform outside the list, when loaded, then the error names the app and the value', () => {
  const root = tempRoot({ heimdall: { platforms: ['web', 'ios'], render: false } });
  try {
    assert.throws(() => loadLogos(root), (e) => /heimdall/.test(e.message) && /ios/.test(e.message));
  } finally { rmSync(root, { recursive: true }); }
});

test('given a missing source file, when loaded, then the error names the path', () => {
  const root = tempRoot({ heimdall: { platforms: ['web'], render: false } }, { 'heimdall/symbol.svg': '<svg/>' });
  try {
    assert.throws(() => loadLogos(root), (e) => e.message.includes(join(root, 'heimdall', 'mono.svg')));
  } finally { rmSync(root, { recursive: true }); }
});

test('given a notification icon for an app without android, when loaded, then the error names the app', () => {
  const svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"/>';
  const root = tempRoot(
    { orpheus: { platforms: ['linux'], render: false, notification: true } },
    { 'orpheus/symbol.svg': svg, 'orpheus/mono.svg': svg },
  );
  try {
    assert.throws(() => loadLogos(root), (e) => /orpheus/.test(e.message) && /android/.test(e.message));
  } finally { rmSync(root, { recursive: true }); }
});

test('given an msix logo for an app without windows, when loaded, then the error names the app', () => {
  const svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"/>';
  const root = tempRoot(
    { alexandria: { platforms: ['linux'], render: false, msix: true } },
    { 'alexandria/symbol.svg': svg, 'alexandria/mono.svg': svg },
  );
  try {
    assert.throws(() => loadLogos(root), (e) => /alexandria/.test(e.message) && /windows/.test(e.message));
  } finally { rmSync(root, { recursive: true }); }
});
