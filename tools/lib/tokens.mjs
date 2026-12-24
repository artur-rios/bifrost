import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

// Resolved from this module, so the default works from any working directory
// (npm runs the scripts of tools/ with tools/ as the working directory).
const DEFAULT_PATH = fileURLToPath(new URL('../../tokens/tokens.json', import.meta.url));

export const APPS = ['heimdall', 'moneta', 'fortuna', 'cerberus', 'orpheus', 'alexandria', 'chimera', 'maestro', 'mosaic'];

export class TokenError extends Error {
  constructor(problems) {
    super(`invalid tokens:\n${problems.join('\n')}`);
    this.name = 'TokenError';
    this.problems = problems;
  }
}

const HEX = /^#[0-9a-f]{6}$/;
const THEMES = ['light', 'dark'];
const NEUTRAL = ['ground', 'background', 'surface', 'raised', 'hover', 'border', 'fieldBorder', 'text', 'muted', 'inverse', 'onInverse'];
const SEMANTIC = ['success', 'warning', 'error', 'info', 'onError'];
const TYPE_FIELDS = ['size', 'height', 'weight', 'tracking'];
const NUMBER_GROUPS = ['radius', 'motion', 'breakpoint', 'size'];

export function loadTokens(path = DEFAULT_PATH) {
  const t = JSON.parse(readFileSync(path, 'utf8'));
  const problems = [];
  const get = (obj, key) => (obj !== null && typeof obj === 'object' ? obj[key] : undefined);

  const hex = (p, v) => {
    if (v === undefined) problems.push(`${p}: missing`);
    else if (typeof v !== 'string' || !HEX.test(v)) problems.push(`${p}: not a six-digit hex`);
  };
  const num = (p, v) => {
    if (v === undefined) problems.push(`${p}: missing`);
    else if (typeof v !== 'number' || !Number.isFinite(v)) problems.push(`${p}: not a number`);
  };
  const numOrScale = (p, v) => {
    if (v !== null && typeof v === 'object') for (const [k, x] of Object.entries(v)) num(`${p}.${k}`, x);
    else num(p, v);
  };

  const c = get(t, 'color');
  for (const [group, keys] of [['neutral', NEUTRAL], ['semantic', SEMANTIC]]) {
    for (const theme of THEMES) {
      for (const k of keys) hex(`color.${group}.${theme}.${k}`, get(get(get(c, group), theme), k));
    }
  }
  for (const theme of THEMES) hex(`color.onAccent.${theme}`, get(get(c, 'onAccent'), theme));
  num('color.tint', get(c, 'tint'));
  hex('color.logoTile', get(c, 'logoTile'));
  for (const app of APPS) {
    const a = get(get(c, 'accent'), app);
    if (a === undefined) { problems.push(`color.accent.${app}: missing`); continue; }
    if (typeof get(a, 'name') !== 'string') problems.push(`color.accent.${app}.name: missing`);
    for (const theme of THEMES) hex(`color.accent.${app}.${theme}`, get(a, theme));
  }

  for (const k of ['sans', 'mono']) {
    if (typeof get(get(t, 'font'), k) !== 'string') problems.push(`font.${k}: missing`);
  }

  const type = get(t, 'type');
  if (type === undefined) problems.push('type: missing');
  else {
    for (const [name, entry] of Object.entries(type)) {
      for (const f of TYPE_FIELDS) {
        const v = get(entry, f);
        if (f === 'size' || f === 'height') numOrScale(`type.${name}.${f}`, v);
        else num(`type.${name}.${f}`, v);
      }
    }
  }

  const space = get(t, 'space');
  if (!Array.isArray(space)) problems.push('space: missing');
  else space.forEach((v, i) => num(`space.${i}`, v));

  for (const g of NUMBER_GROUPS) {
    const group = get(t, g);
    if (group === undefined) { problems.push(`${g}: missing`); continue; }
    for (const [k, v] of Object.entries(group)) {
      if (Array.isArray(v)) v.forEach((x, i) => num(`${g}.${k}.${i}`, x));
      else num(`${g}.${k}`, v);
    }
  }
  const shadow = get(t, 'shadow');
  if (shadow === undefined) problems.push('shadow: missing');
  else {
    for (const [k, s] of Object.entries(shadow)) {
      for (const f of ['y', 'blur', 'alpha']) num(`shadow.${k}.${f}`, get(s, f));
    }
  }

  if (problems.length > 0) throw new TokenError(problems);
  return t;
}
