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

test('given the approved tokens, when pairs are listed, then the gate checks exactly 238 pairs, 119 per theme', () => {
  const pairs = contrastPairs(loadTokens());
  assert.equal(pairs.length, 238);
  for (const theme of ['light', 'dark']) assert.equal(pairs.filter((p) => p.theme === theme).length, 119, theme);
});

test('given the approved tokens, when pairs are listed, then text, muted and every accent are gated on the container tone', () => {
  const pairs = contrastPairs(loadTokens());
  for (const theme of ['light', 'dark']) {
    for (const fg of ['text', 'muted']) {
      const pair = pairs.find((p) => p.theme === theme && p.app === null && p.name === `${fg} on container`);
      assert.ok(pair && pair.min === 4.5, `${theme} ${fg} on container`);
    }
    for (const app of APPS) {
      const pair = pairs.find((p) => p.theme === theme && p.app === app && p.name === 'accent on container');
      assert.ok(pair && pair.min === 4.5, `${theme} ${app} accent on container`);
    }
  }
});

test('given the approved tokens, when pairs are listed, then the focus overlay is gated on each surface it sits on', () => {
  const pairs = contrastPairs(loadTokens());
  for (const theme of ['light', 'dark']) {
    for (const bg of ['background', 'surface', 'ground']) {
      const ring = pairs.find((p) => p.theme === theme && p.name === `focus overlay on ${bg}`);
      assert.ok(ring && ring.min === 3, `${theme} focus overlay on ${bg}`);
      const text = pairs.find((p) => p.theme === theme && p.name === `text on focus overlay of ${bg}`);
      assert.ok(text && text.min === 4.5, `${theme} text on focus overlay of ${bg}`);
    }
  }
});

test('given a focus overlay too faint, when checked, then the overlay pairs of that theme fail', () => {
  const t = structuredClone(loadTokens());
  t.color.focusOverlay.dark = 0.16;
  const bad = failing(contrastPairs(t));
  assert.deepEqual(bad.map((p) => `${p.theme} ${p.name}`).sort(),
    ['dark focus overlay on background', 'dark focus overlay on ground', 'dark focus overlay on surface']);
});
