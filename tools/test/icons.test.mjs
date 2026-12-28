import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, mkdirSync, readdirSync, readFileSync, statSync, symlinkSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, relative } from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { loadTokens } from '../lib/tokens.mjs';
import { loadLogos, markSvg, notificationSvg } from '../lib/logos.mjs';
import { renderPng } from '../lib/render.mjs';
import { planFor, renderAll, writeAll, contactSheetSvg, NOTIFICATION_STRIP } from '../icons.mjs';

const tokens = loadTokens();
const logos = loadLogos();
const paths = (plan) => plan.map((f) => f.path).sort();
const px = (img, x, y) => [...img.rgba.subarray((y * img.width + x) * 4, (y * img.width + x) * 4 + 4)];

const EVERY = ['flutter/mark.png', 'flutter/2.0x/mark.png', 'flutter/3.0x/mark.png', 'contact-sheet.png'];
const WEB = ['web/favicon.svg', 'web/favicon.png', 'web/favicon-16.png', 'web/favicon-48.png', 'web/apple-touch-icon.png',
  'web/icons/Icon-192.png', 'web/icons/Icon-512.png', 'web/icons/Icon-maskable-192.png', 'web/icons/Icon-maskable-512.png'];
const WINDOWS = ['windows/app_icon.ico'];
const LINUX = [16, 24, 32, 48, 64, 128, 256, 512].map((s) => `linux/icon-${s}.png`).concat('linux/icon.svg');
const DENSITIES = ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi'];
const ANDROID = DENSITIES.flatMap((d) => ['ic_launcher', 'ic_launcher_foreground', 'ic_launcher_monochrome'].map((n) => `android/res/mipmap-${d}/${n}.png`))
  .concat('android/res/mipmap-anydpi-v26/ic_launcher.xml', 'android/res/values/ic_launcher_background.xml', 'android/play-store-512.png');

test('given heimdall with all four platforms, when planned, then the list is exactly the table above', () => {
  const plan = planFor('heimdall', ['web', 'android', 'linux', 'windows']);
  assert.deepEqual(paths(plan), [...EVERY, ...WEB, ...WINDOWS, ...LINUX, ...ANDROID].sort());
  assert.equal(new Set(paths(plan)).size, plan.length);
});

test('given moneta with only web, when planned, then nothing for android, linux or windows is listed', () => {
  const plan = planFor('moneta', ['web']);
  assert.deepEqual(paths(plan), [...EVERY, ...WEB].sort());
  assert.ok(plan.every((f) => !/^(android|linux|windows)\//.test(f.path)));
});

const NOTIFICATION = DENSITIES.map((d) => `android/res/drawable-${d}/ic_notification.png`);

test('given an app marked for a notification icon, when planned, then each density has one', () => {
  const plan = planFor('orpheus', ['android', 'linux', 'windows'], { notification: true });
  assert.deepEqual(paths(plan), [...EVERY, ...WINDOWS, ...LINUX, ...ANDROID, ...NOTIFICATION].sort());
  assert.deepEqual(
    plan.filter((f) => f.kind === 'notification').map((f) => f.size),
    [24, 36, 48, 72, 96],
  );
});

test('given an app not marked for a notification icon, when planned or rendered, then it gets none', () => {
  assert.ok(planFor('heimdall', ['web', 'android', 'linux', 'windows']).every((f) => !/ic_notification/.test(f.path)));
  const files = renderAll({ tokens, logos, apps: ['fortuna'] });
  assert.ok([...files.keys()].every((k) => !/ic_notification/.test(k)));
  assert.equal(logos.fortuna.notification, false);
});

test('given a notification icon without android, when planned, then it throws', () => {
  assert.throws(() => planFor('orpheus', ['linux'], { notification: true }), /android/);
});

test('given orpheus, when its notification icons are rendered, then each is white on transparent inside the 2 dp margin', () => {
  assert.equal(logos.orpheus.notification, true);
  const files = renderAll({ tokens, logos, apps: ['orpheus'] });
  const svg = notificationSvg('orpheus', { logos });
  [24, 36, 48, 72, 96].forEach((size, i) => {
    const path = `orpheus/dist/android/res/drawable-${DENSITIES[i]}/ic_notification.png`;
    const bytes = files.get(path);
    assert.ok(bytes, path);
    const img = renderPng(svg, size);
    assert.ok(Buffer.compare(Buffer.from(bytes), img.png) === 0, path);
    assert.equal(img.width, size);
    assert.equal(img.height, size);
    const margin = (2 * size) / 24;
    let drawn = 0;
    for (let y = 0; y < size; y++) {
      for (let x = 0; x < size; x++) {
        const [r, g, b, a] = px(img, x, y);
        if (a === 0) continue;
        drawn++;
        assert.deepEqual([r, g, b], [255, 255, 255], `${path} (${x}, ${y}) is not white`);
        assert.ok(x >= margin && x < size - margin && y >= margin && y < size - margin, `${path} (${x}, ${y}) is in the margin`);
      }
    }
    assert.ok(drawn > size, `${path} has artwork`);
  });
});

test('given orpheus, when its notification icon is composed, then it is the small symbol, all white', () => {
  const svg = notificationSvg('orpheus', { logos });
  assert.match(svg, /viewBox="0 0 24 24"/);
  const colours = [...svg.matchAll(/\b(?:fill|stroke)="([^"]+)"/g)].map((m) => m[1]).filter((c) => c !== 'none');
  assert.ok(colours.length > 0);
  assert.deepEqual([...new Set(colours)], ['#ffffff']);
  for (const d of [...logos.orpheus.small.matchAll(/ d="([^"]+)"/g)].map((m) => m[1])) assert.ok(svg.includes(d), d);
  assert.ok(!svg.includes('M24 38.500 V30'), 'the main symbol\'s bars are not drawn');
});

test('given orpheus, when the contact sheet is drawn, then it ends with the notification icon on a light and a dark strip', () => {
  const without = { ...logos, orpheus: { ...logos.orpheus, notification: false } };
  const draw = (svg) => renderPng(svg, Number(/width="(\d+)"/.exec(svg)[1]));
  const plain = draw(contactSheetSvg('orpheus', tokens, without));
  const sheet = draw(contactSheetSvg('orpheus', tokens, logos));
  assert.equal(sheet.width, plain.width);
  assert.equal(sheet.height, plain.height + 2 * NOTIFICATION_STRIP);
  const rows = plain.width * plain.height * 4;
  assert.ok(Buffer.compare(sheet.rgba.subarray(0, rows), plain.rgba) === 0, 'the rows above are unchanged');
  const strip = (top, bg) => {
    const counts = { bg: 0, other: 0 };
    for (let y = top; y < top + NOTIFICATION_STRIP; y++) {
      for (let x = 0; x < sheet.width; x++) {
        const hex = '#' + px(sheet, x, y).slice(0, 3).map((c) => c.toString(16).padStart(2, '0')).join('');
        counts[hex === bg ? 'bg' : 'other']++;
      }
    }
    return counts;
  };
  const light = strip(plain.height, tokens.color.neutral.light.background);
  const dark = strip(plain.height + NOTIFICATION_STRIP, tokens.color.neutral.dark.background);
  assert.ok(light.bg > light.other && light.other > 0, JSON.stringify(light));
  assert.ok(dark.bg > dark.other && dark.other > 0, JSON.stringify(dark));
  const fortuna = renderAll({ tokens, logos, apps: ['fortuna'] }).get('fortuna/dist/contact-sheet.png');
  assert.ok(Buffer.compare(Buffer.from(fortuna), readFileSync(fileURLToPath(new URL('../../logos/fortuna/dist/contact-sheet.png', import.meta.url)))) === 0);
});

test('given an app marked for an msix logo, when planned, then it gets windows/msix-logo.png at 1240 px', () => {
  const plan = planFor('alexandria', ['linux', 'windows'], { msix: true });
  assert.deepEqual(paths(plan), [...EVERY, ...WINDOWS, ...LINUX, 'windows/msix-logo.png'].sort());
  assert.deepEqual(plan.filter((f) => f.path === 'windows/msix-logo.png').map((f) => [f.kind, f.size]), [['tile', 1240]]);
});

test('given an app not marked for an msix logo, when planned or rendered, then it gets none', () => {
  assert.ok(planFor('orpheus', ['android', 'linux', 'windows']).every((f) => !/msix/.test(f.path)));
  const files = renderAll({ tokens, logos, apps: ['orpheus'] });
  assert.ok([...files.keys()].every((k) => !/msix/.test(k)));
  assert.equal(logos.orpheus.msix, false);
});

test('given an msix logo without windows, when planned, then it throws and names the app', () => {
  assert.throws(() => planFor('alexandria', ['linux'], { msix: true }), (e) => /alexandria/.test(e.message) && /windows/.test(e.message));
});

test('given alexandria, when its msix logo is rendered, then it is the .ico\'s rounded tile at 1240 px on a clear ground', () => {
  assert.equal(logos.alexandria.msix, true);
  const files = renderAll({ tokens, logos, apps: ['alexandria'] });
  const bytes = files.get('alexandria/dist/windows/msix-logo.png');
  assert.ok(bytes, 'alexandria/dist/windows/msix-logo.png');
  const svg = markSvg('alexandria', tokens, { shape: 'tile', logos });
  const img = renderPng(svg, 1240);
  assert.ok(Buffer.compare(Buffer.from(bytes), img.png) === 0, 'the tile mark at 1240 px');
  assert.equal(img.width, 1240);
  assert.equal(img.height, 1240);
  assert.equal(px(img, 0, 0)[3], 0, 'the corner is clear');
  assert.deepEqual(px(img, 0, 620), [0x0a, 0x0a, 0x0a, 255], 'the tile runs to the edge');
  // The .ico's 256 frame, its last entry and a PNG, is the same drawing.
  const ico = Buffer.from(files.get('alexandria/dist/windows/app_icon.ico'));
  const last = 6 + 16 * (ico.readUInt16LE(4) - 1);
  const frame = ico.subarray(ico.readUInt32LE(last + 12), ico.readUInt32LE(last + 12) + ico.readUInt32LE(last + 8));
  assert.ok(Buffer.compare(frame, renderPng(svg, 256).png) === 0, 'the .ico\'s 256 frame');
});

test('given an app marked for an msix logo, when the contact sheet is drawn, then it is unchanged', () => {
  const without = { ...logos, alexandria: { ...logos.alexandria, msix: false } };
  assert.equal(contactSheetSvg('alexandria', tokens, logos), contactSheetSvg('alexandria', tokens, without));
});

const TAURI_PNGS = [['32x32', 32], ['128x128', 128], ['128x128@2x', 256], ['icon', 512]];
const TAURI = [...TAURI_PNGS.map(([name]) => `tauri/${name}.png`), 'tauri/icon.ico'];

test('given tauri, when planned, then it lists the five files tauri\'s bundle names', () => {
  const plan = planFor('mosaic', ['tauri']);
  assert.deepEqual(paths(plan), [...EVERY, ...TAURI].sort());
  const entry = (path) => plan.find((f) => f.path === path);
  for (const [name, size] of TAURI_PNGS) {
    assert.deepEqual(entry(`tauri/${name}.png`), { path: `tauri/${name}.png`, kind: 'tile', size });
  }
  assert.deepEqual(entry('tauri/icon.ico'), { path: 'tauri/icon.ico', kind: 'ico', sizes: [16, 20, 24, 32, 40, 48, 64, 256] });
});

test('given mosaic, when planned with its platforms, then it has the web, android and tauri files and none for linux or windows', () => {
  const plan = planFor('mosaic', logos.mosaic.platforms);
  assert.deepEqual(paths(plan), [...EVERY, ...WEB, ...ANDROID, ...TAURI].sort());
  assert.ok(plan.every((f) => !/^(linux|windows)\//.test(f.path)));
});

test('given mosaic, when its tauri icons are rendered, then each png is 8-bit rgba at its size', () => {
  const files = renderAll({ tokens, logos, apps: ['mosaic'] });
  const svg = markSvg('mosaic', tokens, { shape: 'tile', logos });
  for (const [name, size] of TAURI_PNGS) {
    const path = `mosaic/dist/tauri/${name}.png`;
    assert.ok(files.get(path), path);
    const bytes = Buffer.from(files.get(path));
    // The PNG's IHDR: width, height, bit depth, colour type (6 is RGBA, the only one Tauri accepts).
    assert.deepEqual([bytes.readUInt32BE(16), bytes.readUInt32BE(20), bytes[24], bytes[25]], [size, size, 8, 6], path);
    const img = renderPng(svg, size);
    assert.ok(Buffer.compare(bytes, img.png) === 0, `${path} is the tile mark`);
    assert.equal(px(img, 0, 0)[3], 0, `${path}'s corner is clear`);
  }
});

test('given mosaic, when its tauri ico is rendered, then it holds eight images and its 256 frame is the tile\'s png', () => {
  const files = renderAll({ tokens, logos, apps: ['mosaic'] });
  const bytes = files.get('mosaic/dist/tauri/icon.ico');
  assert.ok(bytes, 'mosaic/dist/tauri/icon.ico');
  const ico = Buffer.from(bytes);
  assert.equal(ico.readUInt16LE(4), 8);
  const last = 6 + 16 * 7;
  const frame = ico.subarray(ico.readUInt32LE(last + 12), ico.readUInt32LE(last + 12) + ico.readUInt32LE(last + 8));
  assert.ok(Buffer.compare(frame, renderPng(markSvg('mosaic', tokens, { shape: 'tile', logos }), 256).png) === 0, 'the 256 frame');
});

test('given the heimdall mark, when rendered at 16 and at 512, then the corner pixel is transparent and the centre column has accent pixels', () => {
  const svg = markSvg('heimdall', tokens, { shape: 'tile', logos });
  for (const size of [16, 512]) {
    const img = renderPng(svg, size);
    assert.equal(px(img, 0, 0)[3], 0, `corner at ${size}`);
    let accent = 0;
    for (let y = 0; y < size; y++) {
      const [r, g, b, a] = px(img, size >> 1, y);
      if (a > 200 && b > 200 && r < 160) accent++;
    }
    assert.ok(accent > 0, `accent at ${size}`);
  }
});

test('given the maskable icon, when rendered, then its corner pixel is the tile colour', () => {
  const img = renderPng(markSvg('heimdall', tokens, { shape: 'full', scale: 0.8, logos }), 192);
  assert.deepEqual(px(img, 0, 0), [0x0a, 0x0a, 0x0a, 255]);
  assert.equal(tokens.color.logoTile, '#0a0a0a');
});

test('given a half transparent pixel, when rendered, then the rgba is straight, not premultiplied', () => {
  const img = renderPng('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1 1"><rect width="1" height="1" fill="#ff0000" fill-opacity="0.5"/></svg>', 1);
  const [r, , , a] = px(img, 0, 0);
  assert.ok(r >= 250 && a > 100 && a < 160, `r=${r} a=${a}`);
});

test('given the same sources, when rendered twice, then the bytes are identical', () => {
  const run = () => renderAll({ tokens, logos, apps: ['heimdall'] });
  const a = run();
  const b = run();
  assert.deepEqual([...a.keys()], [...b.keys()]);
  for (const [k, v] of a) assert.ok(Buffer.compare(Buffer.from(v), Buffer.from(b.get(k))) === 0, k);
});

test('given the heimdall render, when read, then the xml is the adaptive icon and ends with a newline', () => {
  const files = renderAll({ tokens, logos, apps: ['heimdall'] });
  const xml = files.get('heimdall/dist/android/res/mipmap-anydpi-v26/ic_launcher.xml').toString();
  assert.match(xml, /<adaptive-icon[^>]*>/);
  assert.match(xml, /<background android:drawable="@color\/ic_launcher_background"\/>/);
  assert.match(xml, /<foreground android:drawable="@mipmap\/ic_launcher_foreground"\/>/);
  assert.match(xml, /<monochrome android:drawable="@mipmap\/ic_launcher_monochrome"\/>/);
  assert.ok(xml.endsWith('\n'));
  const bg = files.get('heimdall/dist/android/res/values/ic_launcher_background.xml').toString();
  assert.match(bg, /#0A0A0A<\/color>/);
  assert.ok(bg.endsWith('\n'));
  assert.equal(files.get('heimdall/dist/web/favicon.svg').toString(), markSvg('heimdall', tokens, { logos }));
});

function walk(dir, base = dir) {
  return readdirSync(dir).flatMap((n) => {
    const p = join(dir, n);
    return statSync(p).isDirectory() ? walk(p, base) : [relative(base, p).split('\\').join('/')];
  });
}

test('given the committed icon set, when compared with a fresh render, then the file list and the bytes are equal', () => {
  const root = fileURLToPath(new URL('../../logos', import.meta.url));
  const fresh = renderAll({ tokens, logos });
  const rendered = Object.keys(logos).filter((app) => logos[app].render);
  const committed = [
    ...rendered.flatMap((app) => walk(join(root, app, 'dist')).map((p) => `${app}/dist/${p}`)),
    'family.png',
  ].sort();
  assert.deepEqual([...fresh.keys()].sort(), committed);
  for (const [path, bytes] of fresh) {
    assert.ok(Buffer.compare(Buffer.from(bytes), readFileSync(join(root, path))) === 0, `${path} is stale: run npm run icons`);
  }
});

test('given a symlinked path to the script, when run, then the cli runs as the entry point', () => {
  // Only checks the entry-point guard: an unknown flag makes the cli fail fast without rendering.
  const dir = mkdtempSync(join(tmpdir(), 'bifrost-icons-'));
  try {
    const link = join(dir, 'icons-link.mjs');
    symlinkSync(fileURLToPath(new URL('../icons.mjs', import.meta.url)), link);
    const r = spawnSync(process.execPath, [link, '--bogus'], { encoding: 'utf8' });
    assert.notEqual(r.status, 0);
    assert.match(r.stderr, /--bogus/);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});

test('given an app with a small symbol, when rendered, then 24 px and under use it and larger sizes do not', () => {
  const files = renderAll({ tokens, logos, apps: ['orpheus'] });
  const small = { ...logos, orpheus: { ...logos.orpheus, symbol: logos.orpheus.small } };
  assert.ok(logos.orpheus.small && logos.fortuna.small);
  const same = (path, svg, size) => Buffer.compare(Buffer.from(files.get(`orpheus/dist/${path}`)), renderPng(svg, size).png) === 0;
  assert.ok(same('linux/icon-16.png', markSvg('orpheus', tokens, { logos: small }), 16));
  assert.ok(same('linux/icon-24.png', markSvg('orpheus', tokens, { logos: small }), 24));
  assert.ok(same('linux/icon-32.png', markSvg('orpheus', tokens, { logos }), 32));
});

test('given each small symbol, when its colours are listed, then they stay on the grid and in the palette', () => {
  for (const app of Object.keys(logos).filter((a) => logos[a].small)) {
    const svg = logos[app].small;
    assert.match(svg, /viewBox="0 0 64 64"/, app);
    const allowed = new Set([tokens.color.accent[app].dark, '#ffffff', tokens.color.logoTile]);
    for (const m of svg.matchAll(/\b(?:fill|stroke)="(#[0-9a-f]{6})"/g)) assert.ok(allowed.has(m[1]), `${app} uses ${m[1]}`);
  }
});

test('given stale files, an empty directory and a symlink in dist, when written, then only the plan is left and nothing outside is touched', () => {
  const dir = mkdtempSync(join(tmpdir(), 'bifrost-clean-'));
  try {
    const root = join(dir, 'logos');
    const dist = join(root, 'app', 'dist');
    const outside = join(dir, 'outside');
    mkdirSync(join(outside, 'deep'), { recursive: true });
    writeFileSync(join(outside, 'keep.txt'), 'outside');
    writeFileSync(join(outside, 'deep', 'keep.txt'), 'outside');
    mkdirSync(join(dist, 'web'), { recursive: true });
    mkdirSync(join(dist, 'old', 'empty'), { recursive: true });
    writeFileSync(join(dist, 'web', 'stale.png'), 'stale');
    writeFileSync(join(dist, 'web', 'favicon.svg'), 'old');
    symlinkSync(outside, join(dist, 'linked'), 'dir');
    symlinkSync(join(outside, 'keep.txt'), join(dist, 'web', 'linked.txt'));

    writeAll(new Map([['app/dist/web/favicon.svg', Buffer.from('new')]]), root);

    assert.deepEqual(walk(dist), ['web/favicon.svg']);
    assert.equal(readFileSync(join(dist, 'web', 'favicon.svg'), 'utf8'), 'new');
    assert.equal(existsSync(join(dist, 'old')), false);
    assert.equal(readFileSync(join(outside, 'keep.txt'), 'utf8'), 'outside');
    assert.equal(readFileSync(join(outside, 'deep', 'keep.txt'), 'utf8'), 'outside');
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});

for (const linked of ['dist', 'app']) {
  test(`given ${linked === 'dist' ? 'dist' : 'the app folder'} as a symbolic link, when written, then it refuses, names the path and leaves the target alone`, () => {
    const dir = mkdtempSync(join(tmpdir(), 'bifrost-linked-'));
    try {
      const root = join(dir, 'logos');
      const outside = join(dir, 'outside');
      mkdirSync(join(outside, 'web'), { recursive: true });
      writeFileSync(join(outside, 'web', 'stale.png'), 'outside');
      writeFileSync(join(outside, 'keep.txt'), 'outside');
      let link;
      if (linked === 'dist') {
        mkdirSync(join(root, 'app'), { recursive: true });
        link = join(root, 'app', 'dist');
      } else {
        mkdirSync(join(outside, 'dist'), { recursive: true });
        writeFileSync(join(outside, 'dist', 'stale.png'), 'outside');
        mkdirSync(root, { recursive: true });
        link = join(root, 'app');
      }
      symlinkSync(outside, link, 'dir');
      const before = walk(outside);

      assert.throws(
        () => writeAll(new Map([['app/dist/web/favicon.svg', Buffer.from('new')]]), root),
        (e) => e.message.includes(link),
      );

      assert.deepEqual(walk(outside), before);
      assert.equal(readFileSync(join(outside, 'keep.txt'), 'utf8'), 'outside');
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  });
}
