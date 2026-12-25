import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { renderCss, renderDart, renderStaticDart } from '../generate.mjs';
import { loadTokens } from '../lib/tokens.mjs';

const root = (p) => fileURLToPath(new URL(`../../${p}`, import.meta.url));

test('given the tokens, when css is rendered, then light sits on :root and dark is reachable by attribute and by system', () => {
  const css = renderCss(loadTokens())['bifrost.css'];
  assert.match(css, /:root\{[^}]*--bf-background:#ffffff/); assert.match(css, /:root\[data-theme="dark"\]\{[^}]*--bf-background:#121212/);
  assert.match(css, /@media \(prefers-color-scheme: ?dark\)\{:root:not\(\[data-theme="light"\]\)\{[^}]*--bf-background:#121212/);
});
test('given the tokens, when css is rendered, then each app has its accent file', () => { const f = renderCss(loadTokens()); assert.match(f['accent-moneta.css'], /--bf-accent:#0d6e45/); assert.match(f['accent-moneta.css'], /--bf-accent:#3ddc84/); assert.equal(Object.keys(f).filter((k) => k.startsWith('accent-')).length, 9); });
test('given the tokens, when dart is rendered, then accents and neutrals are const colours', () => {
  const d = renderDart(loadTokens());
  assert.match(d, /static const heimdall = BifrostAccent\(\s*light: Color\(0xFF1459B3\),\s*dark: Color\(0xFF62B0FF\),?\s*\)/);
  assert.match(d, /fieldBorder: Color\(0xFF858585\)/);
  assert.match(d, /static const double s56 = 56/);
});
test('given the same tokens, when rendered twice, then the output is identical', () => assert.deepEqual(renderCss(loadTokens()), renderCss(loadTokens())));
test('given the tokens, when the static dart is rendered, then it imports nothing from flutter and carries the css', () => { const d = renderStaticDart(loadTokens()); assert.doesNotMatch(d, /import /); assert.match(d, /const String bifrostCss = /); assert.match(d, /'heimdall': /); });
test('given the tokens, when css is rendered, then accent tint, shadows, ring and type are present', () => {
  const f = renderCss(loadTokens());
  assert.match(f['accent-moneta.css'], /--bf-accent-tint:#[0-9a-f]{6}/);
  assert.match(f['bifrost.css'], /--bf-shadow-1:0 4px 16px rgb\(0 0 0 \/ 0\.16\)/);
  assert.match(f['bifrost.css'], /--bf-focus-ring:2px solid var\(--bf-accent\)/);
  assert.match(f['bifrost.css'], /--bf-ease:cubic-bezier\(0\.2, ?0, ?0, ?1\)/);
  assert.match(f['bifrost.css'], /--bf-type-display-size-compact:34px/);
  assert.match(f['bifrost.css'], /--bf-type-label-tracking:0\.07em/);
  assert.match(f['fonts.css'], /font-display: ?swap/);
});
test('given the generated dart files on disk, when compared with a fresh render, then they are identical', () => {
  const t = loadTokens();
  assert.equal(readFileSync(root('packages/bifrost_ui/lib/src/tokens.g.dart'), 'utf8'), renderDart(t));
  assert.equal(readFileSync(root('packages/bifrost_ui/lib/static.g.dart'), 'utf8'), renderStaticDart(t));
});
test('given the generated css files on disk, when compared with a fresh render, then they are identical', () => {
  for (const [name, text] of Object.entries(renderCss(loadTokens()))) {
    assert.equal(readFileSync(root(`css/${name}`), 'utf8'), text, name);
  }
});
test('given a token set with another focus ring width, when css is rendered, then the focus ring uses that width', () => {
  const t = structuredClone(loadTokens());
  t.size.focusRing = 3;
  assert.match(renderCss(t)['bifrost.css'], /--bf-focus-ring:3px solid var\(--bf-accent\)/);
});

test('given the tokens, when css is rendered, then every size token is a px variable', () => {
  const t = loadTokens();
  const css = renderCss(t)['bifrost.css'];
  for (const [k, v] of Object.entries(t.size)) {
    const name = k.replace(/[A-Z]/g, (c) => `-${c.toLowerCase()}`);
    assert.match(css, new RegExp(`--bf-size-${name}:${v}px;`), k);
  }
  assert.match(css, /--bf-size-focus-offset:2px;/);
});

test('given the tokens, when rendered, then the short-window height is a size in Dart and CSS', () => {
  const t = loadTokens();
  assert.equal(t.size.shortWindow, 480);
  assert.match(renderCss(t)['bifrost.css'], /--bf-size-short-window:480px;/);
  assert.match(renderDart(t), /static const double shortWindow = 480;/);
});

test('given the tokens, when rendered, then the page inset of each window class is a size in Dart and CSS', () => {
  const t = loadTokens();
  const css = renderCss(t)['bifrost.css'];
  const dart = renderDart(t);
  for (const [cls, v] of [['Compact', 16], ['Medium', 24], ['Expanded', 40]]) {
    assert.equal(t.size[`pageInset${cls}`], v, cls);
    assert.match(css, new RegExp(`--bf-size-page-inset-${cls.toLowerCase()}:${v}px;`), cls);
    assert.match(dart, new RegExp(`static const double pageInset${cls} = ${v};`), cls);
  }
});

test('given the tokens, when rendered, then the container tone sits between the card and the line in Dart and CSS', () => {
  const t = loadTokens();
  assert.equal(t.color.neutral.light.container, '#e4e4e4');
  assert.equal(t.color.neutral.dark.container, '#262626');
  const css = renderCss(t)['bifrost.css'];
  assert.match(css, /:root\{[^}]*--bf-container:#e4e4e4/);
  assert.match(css, /:root\[data-theme="dark"\]\{[^}]*--bf-container:#262626/);
  assert.match(renderDart(t), /container: Color\(0xFFE4E4E4\)/);
});

test('given the tokens, when css is rendered, then the focus overlay is the text colour at its opacity per theme', () => {
  const css = renderCss(loadTokens())['bifrost.css'];
  assert.match(css, /:root\{[^}]*--bf-focus-overlay:rgb\(10 10 10 \/ 0\.46\)/);
  assert.match(css, /:root\[data-theme="dark"\]\{[^}]*--bf-focus-overlay:rgb\(255 255 255 \/ 0\.37\)/);
});

test('given the tokens, when dart is rendered, then the focus overlay has a value per theme', () => {
  const d = renderDart(loadTokens());
  assert.match(d, /abstract final class BifrostFocusOverlay \{\s*static const double light = 0\.46;\s*static const double dark = 0\.37;\s*\}/);
});

test('given the fonts stylesheet on disk, when its urls are read, then each names a file that exists', () => {
  const css = readFileSync(root('css/fonts.css'), 'utf8');
  const urls = [...css.matchAll(/url\("?([^")]+)"?\)/g)].map((m) => m[1]);
  assert.equal(urls.length, 7);
  for (const u of urls) assert.ok(existsSync(fileURLToPath(new URL(u, pathToFileURL(root('css/fonts.css'))))), u);
});

test('given the tokens, when dart is rendered, then an accent compares by its two colours', () => {
  const d = renderDart(loadTokens());
  assert.match(d, /bool operator ==\(Object other\) =>\s*other is BifrostAccent && other\.light == light && other\.dark == dark;/);
  assert.match(d, /int get hashCode => Object\.hash\(light, dark\);/);
});

test('given the tokens, when rendered, then the navigation label style is 12 on 16 at 600 in dart and css', () => {
  const t = loadTokens();
  assert.match(renderDart(t), /static const navLabel = BifrostTypeStyle\(\s*size: 12,\s*height: 16,\s*weight: FontWeight\.w600,\s*tracking: 0,?\s*\);/);
  const css = renderCss(t)['bifrost.css'];
  assert.match(css, /--bf-type-nav-label-size:12px;/);
  assert.match(css, /--bf-type-nav-label-weight:600;/);
});
