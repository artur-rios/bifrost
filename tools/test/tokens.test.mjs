import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, readFileSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { loadTokens, TokenError, APPS } from '../lib/tokens.mjs';

const REAL = new URL('../../tokens/tokens.json', import.meta.url);
const NINE = ['heimdall', 'moneta', 'fortuna', 'cerberus', 'orpheus', 'alexandria', 'chimera', 'maestro', 'mosaic'];

function broken(edit) {
  const dir = mkdtempSync(join(tmpdir(), 'bifrost-'));
  try {
    const t = JSON.parse(readFileSync(REAL, 'utf8'));
    edit(t);
    const file = join(dir, 'tokens.json');
    writeFileSync(file, JSON.stringify(t));
    return file;
  } finally {
    // file is read inside the assertion, so remove lazily
    setImmediate(() => rmSync(dir, { recursive: true, force: true }));
  }
}

test('given the token file, when loaded, then it has the nine apps in order', () => assert.deepEqual(Object.keys(loadTokens(REAL.pathname).color.accent), NINE));
test('given the loader, when APPS is read, then it lists the nine apps in order', () => assert.deepEqual(APPS, NINE));
test('given no path, when loaded from another working directory, then the default file is read', () => assert.equal(loadTokens().color.tint, 0.14));

test('given a token file without a dark muted colour and with a three-digit hex, when loaded, then both paths are named', () => {
  const tmp = broken((t) => { delete t.color.neutral.dark.muted; t.color.accent.moneta.light = '#0d6'; });
  assert.throws(() => loadTokens(tmp), (e) => e instanceof TokenError
    && e.problems.includes('color.neutral.dark.muted: missing')
    && e.problems.includes('color.accent.moneta.light: not a six-digit hex'));
});

test('given an accent without a name, when loaded, then the path is named', () => {
  const tmp = broken((t) => { delete t.color.accent.fortuna.name; });
  assert.throws(() => loadTokens(tmp), (e) => e instanceof TokenError && e.problems.includes('color.accent.fortuna.name: missing'));
});

test('given a type entry without a weight, when loaded, then the path is named', () => {
  const tmp = broken((t) => { delete t.type.body.weight; });
  assert.throws(() => loadTokens(tmp), (e) => e instanceof TokenError && e.problems.includes('type.body.weight: missing'));
});

test('given a number written as a string, when loaded, then the path is named', () => {
  const tmp = broken((t) => { t.size.control = '44'; });
  assert.throws(() => loadTokens(tmp), (e) => e instanceof TokenError && e.problems.includes('size.control: not a number'));
});

test('given a missing app, when loaded, then the app is named', () => {
  const tmp = broken((t) => { delete t.color.accent.mosaic; });
  assert.throws(() => loadTokens(tmp), (e) => e instanceof TokenError && e.problems.includes('color.accent.mosaic: missing'));
});

test('given a neutral in the light theme only, when loaded, then the extra key is named', () => {
  const tmp = broken((t) => { t.color.neutral.light.shade = '#123456'; });
  assert.throws(() => loadTokens(tmp), (e) => e instanceof TokenError && e.problems.includes('color.neutral.light.shade: unknown'));
});

test('given a semantic colour in the dark theme only, when loaded, then the extra key is named', () => {
  const tmp = broken((t) => { t.color.semantic.dark.notice = '#123456'; });
  assert.throws(() => loadTokens(tmp), (e) => e instanceof TokenError && e.problems.includes('color.semantic.dark.notice: unknown'));
});

test('given unknown keys at the top, in color, in an accent and in a type entry, when loaded, then each is named', () => {
  const tmp = broken((t) => {
    t.colour = {};
    t.color.shade = '#123456';
    t.color.accent.heimdall.mid = '#123456';
    t.color.accent.zeus = { name: 'Zeus', light: '#123456', dark: '#654321' };
    t.type.body.style = 'italic';
  });
  assert.throws(() => loadTokens(tmp), (e) => e instanceof TokenError
    && ['colour: unknown', 'color.shade: unknown', 'color.accent.heimdall.mid: unknown', 'color.accent.zeus: unknown',
      'type.body.style: unknown'].every((p) => e.problems.includes(p)));
});

test('given a focus overlay missing in dark and out of range in light, when loaded, then both paths are named', () => {
  const tmp = broken((t) => { delete t.color.focusOverlay.dark; t.color.focusOverlay.light = 1.5; });
  assert.throws(() => loadTokens(tmp), (e) => e instanceof TokenError
    && e.problems.includes('color.focusOverlay.dark: missing')
    && e.problems.includes('color.focusOverlay.light: not an opacity'));
});
