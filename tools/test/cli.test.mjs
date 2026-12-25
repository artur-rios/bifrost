import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, readFileSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const TOOLS = fileURLToPath(new URL('../', import.meta.url));
const REAL_TOKENS = fileURLToPath(new URL('../../tokens/tokens.json', import.meta.url));

// Runs `fn` with a fresh directory that holds `link`, a symbolic link to tools/.
function throughLink(fn) {
  const dir = mkdtempSync(join(tmpdir(), 'bifrost-cli-'));
  try {
    const link = join(dir, 'link');
    symlinkSync(TOOLS, link, 'dir');
    return fn(dir, link);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

const run = (script, args = []) => spawnSync(process.execPath, [script, ...args], { encoding: 'utf8' });

function tokensWith(dir, edit) {
  const t = JSON.parse(readFileSync(REAL_TOKENS, 'utf8'));
  edit(t);
  const file = join(dir, 'tokens.json');
  writeFileSync(file, JSON.stringify(t));
  return file;
}

test('given a symlinked tools directory, when the contrast gate runs, then it checks every pair', () => {
  throughLink((_, link) => {
    const r = run(join(link, 'contrast.mjs'));
    assert.equal(r.status, 0, r.stderr);
    assert.match(r.stdout, /^\d+ pairs, all pass$/m);
  });
});

test('given a token file with a failing pair, when the contrast gate runs on it, then it exits 1 and names the pair', () => {
  throughLink((dir, link) => {
    const file = tokensWith(dir, (t) => { t.color.neutral.light.muted = '#b0b0b0'; });
    const r = run(join(link, 'contrast.mjs'), ['--tokens', file]);
    assert.equal(r.status, 1);
    assert.match(r.stdout, /FAIL light muted on background/);
  });
});

test('given a symlinked tools directory, when the generator runs, then it writes the css and the dart', () => {
  throughLink((dir, link) => {
    const out = join(dir, 'out');
    const r = run(join(link, 'generate.mjs'), ['--out', out]);
    assert.equal(r.status, 0, r.stderr);
    for (const p of ['css/bifrost.css', 'css/fonts.css', 'css/accent-heimdall.css',
      'packages/bifrost_ui/lib/src/tokens.g.dart', 'packages/bifrost_ui/lib/static.g.dart']) {
      assert.ok(existsSync(join(out, p)), p);
    }
  });
});

test('given a token file with a key in one theme only, when the generator runs on it, then it writes nothing', () => {
  throughLink((dir, link) => {
    const file = tokensWith(dir, (t) => { t.color.neutral.light.shade = '#123456'; });
    const out = join(dir, 'out');
    const r = run(join(link, 'generate.mjs'), ['--tokens', file, '--out', out]);
    assert.equal(r.status, 1);
    assert.match(r.stderr, /color\.neutral\.light\.shade: unknown/);
    assert.equal(existsSync(out), false);
  });
});

test('given a symlinked tools directory, when the icon renderer runs, then it writes the icon set', () => {
  throughLink((dir, link) => {
    const out = join(dir, 'out');
    const r = run(join(link, 'icons.mjs'), ['--out', out]);
    assert.equal(r.status, 0, r.stderr);
    assert.match(r.stdout, /^heimdall: \d+ files$/m);
    assert.ok(existsSync(join(out, 'heimdall', 'dist', 'web', 'favicon.svg')));
    assert.ok(existsSync(join(out, 'family.png')));
  });
});

test('given an unknown argument, when each cli runs, then it fails and names the argument', () => {
  for (const script of ['contrast.mjs', 'generate.mjs', 'icons.mjs']) {
    const r = run(join(TOOLS, script), ['--bogus']);
    assert.notEqual(r.status, 0, script);
    assert.match(r.stderr, /--bogus/, script);
  }
});
