import { test } from 'node:test';
import assert from 'node:assert/strict';
import { contrastPairs, failing } from '../contrast.mjs';
import { loadTokens, APPS } from '../lib/tokens.mjs';

test('given the approved tokens, when every pair is checked, then none fails', () => {
  assert.deepEqual(failing(contrastPairs(loadTokens())), []);
});

test('given the approved tokens, when pairs are listed, then both themes and all nine apps are covered', () => {
  const pairs = contrastPairs(loadTokens());
  assert.deepEqual([...new Set(pairs.map((p) => p.theme))].sort(), ['dark', 'light']);
  for (const theme of ['light', 'dark']) {
    for (const app of APPS) {
      assert.ok(pairs.some((p) => p.theme === theme && p.app === app), `${app} missing in ${theme}`);
    }
  }
});

test('given a muted colour too light for white, when checked, then that pair is reported with its ratio', () => {
  const t = structuredClone(loadTokens());
  t.color.neutral.light.muted = '#b0b0b0';
  const bad = failing(contrastPairs(t));
  assert.ok(bad.some((p) => p.theme === 'light' && p.name === 'muted on background' && p.ratio < 4.5));
});
