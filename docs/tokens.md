# Tokens

The tokens are every value the system is made of: colour, type, spacing, radius, shadow, motion,
breakpoints and sizes. They live in one file, [`tokens/tokens.json`](../tokens/tokens.json). Nothing else in
the repository types one of these values by hand: a generator writes the Dart and the CSS from the file.

This page explains the groups and where to read their values. It does not repeat the values, so it cannot
fall out of date.

## Where to read the values

- The source: [`tokens/tokens.json`](../tokens/tokens.json).
- Rendered, in both themes and three widths: the gallery's Foundations page, as golden images in
  [`gallery/test/goldens/`](../gallery/test/goldens), for example
  [foundations_light_1440.png](../gallery/test/goldens/foundations_light_1440.png) and
  [foundations_dark_1440.png](../gallery/test/goldens/foundations_dark_1440.png).
- Generated Dart: [`packages/bifrost_ui/lib/src/tokens.g.dart`](../packages/bifrost_ui/lib/src/tokens.g.dart).
- Generated CSS: [`css/bifrost.css`](../css/bifrost.css) and one `css/accent-<app>.css` per app.

## The groups

| Group in `tokens.json` | What it is | In Dart | In CSS |
|---|---|---|---|
| `color.neutral` | The greys of every app, light and dark: `ground`, `background`, `surface`, `raised`, `hover`, `container`, `border`, `fieldBorder`, `text`, `muted` | `BifrostColors` (through the theme) | `--bf-ground`, `--bf-background`, ... |
| `color.semantic` | `success`, `warning`, `error`, `info`, the same in every app | `BifrostColors` | `--bf-success`, ... |
| `color.onAccent`, `color.tint`, `color.logoTile` | Text on an accent fill, how strongly a colour is mixed into a tint, and the logo tile colour | `BifrostOnAccent`, `BifrostColors.accentTint` | `--bf-on-accent`, `--bf-accent-tint` |
| `color.focusOverlay` | The opacity of `text` that marks a focused row, toggle or navigation item, one per theme | `BifrostFocusOverlay`, `BifrostColors.focusOverlay` | `--bf-focus-overlay` |
| `color.accent` | One accent per app, with a deep value for light and a vivid one for dark | `BifrostAccents.<app>` | `css/accent-<app>.css` |
| `font` | Geist for the interface, JetBrains Mono for code | `BifrostFonts` | `--bf-font-sans`, `--bf-font-mono` |
| `type` | The type scale: size, line height, weight and tracking of each style, `navLabel` for navigation labels among them | `BifrostTypeScale`, `BifrostTextStyles` | `--bf-type-<style>-size`, ... |
| `space` | The spacing steps, on a 4 px base (`BifrostSpace.s4` is the first step) | `BifrostSpace.s4` ... `s56` | `--bf-space-4` ... |
| `radius` | `field`, `card`, `dialog`, `cover`, `pill` | `BifrostRadius` | `--bf-radius-*` |
| `shadow` | Two levels, for things that float | not generated: the component themes give dialogs, sheets, menus and the toast Material's elevation 2 | `--bf-shadow-1`, `--bf-shadow-2` |
| `motion` | Three durations and one easing | `BifrostMotion` | `--bf-motion-*`, `--bf-ease` |
| `breakpoint` | Where the window classes start | `BifrostBreakpoints` | |
| `size` | Control, row and navigation heights, panel gap, content maximums, focus ring and its offset, minimum target, the height under which a window is short, the page inset of each window class (`pageInsetCompact`, `pageInsetMedium`, `pageInsetExpanded`), and the height of a slider's track (`sliderTrack`) | `BifrostSizes`; the page inset also as `bifrostPageInset(windowClass)` and `context.bifrostPageInset` | `--bf-size-<name>`, for example `--bf-size-focus-offset` and `--bf-size-page-inset-compact` |

The neutrals and semantic colours are the same in all nine apps and are never overridden by one.

### The surface ladder

Each surface sits on the one before it and is a visible step from it, in both themes:

| Step | Light | Dark |
|---|---|---|
| The page (`background`) | `background` `#ffffff` | `background` `#121212` |
| A dialog, sheet or menu | `background` `#ffffff` | `surface` `#1b1b1b` |
| A card | `raised` `#f0f0f0` | `surface` `#1b1b1b` |
| A fill on a card (`container`) | `container` `#e4e4e4` | `container` `#262626` |

`container` is the tonal button's fill, `ColorScheme.secondaryContainer`, `surfaceContainerHigh` and
`surfaceContainerHighest`, the elevated button, the search bar, a switch's track when off, a selected list
tile and the neutral `BifrostStatusPill`. Against the card it is 1.12:1 in light and 1.14:1 in dark, and
against the page 1.27:1 and 1.24:1. In dark it has `raised`'s value; in light it is one step darker than
the card, because the light card is `raised`. The contrast gate checks `text`, `muted` and every accent on
it.

The `label` type style is not uppercase, in Dart or in CSS: a text style cannot change case, and the package
does not rewrite an app's strings.

The page inset is three sizes, one per window class, with the wide class using the expanded one. On the web
there is no media query for it: pick the variable for the layout you are in. See
[layout](layout.md#the-page-inset).

## The accents

Each app has one accent with two values. The deep one is for light mode: fills carry white text and it is
readable as text on white. The vivid one is for dark mode: fills carry near-black text. The vivid value is
also the colour of the logo.

All nine are in `color.accent` of the token file, so the contrast gate covers them and the icon renderer
uses them. To see them side by side, look at the family sheet:

![The nine marks in their accent colours](../logos/family.png)

To read the values, open [`css/accent-heimdall.css`](../css/accent-heimdall.css) (and the eight siblings), or
`BifrostAccents` in the generated Dart. An app selects its own by name: `BifrostAccents.heimdall`.

## How the colours are used

In Dart, an app reads colours from the theme and never builds them:

```dart
final colors = BifrostColors.of(context);
final muted = colors.muted;
```

`BifrostColors` is a theme extension added by `BifrostTheme`, so it follows the brightness and the accent.
Calling `BifrostColors.of` without a Bifrost theme above the widget is a programming error.

On the web, the variables follow `data-theme`; see [adopting.md](adopting.md).

## How to change a value

1. Edit `tokens/tokens.json`. Nothing else is edited by hand.
2. With Node 24 or later on your PATH, run the checks and the generator, from the repository root:

   ```bash
   npm ci --prefix tools
   npm run contrast --prefix tools    # fails if a colour pair drops under its ratio
   npm run generate --prefix tools    # rewrites css/ and the two .g.dart files
   npm run icons --prefix tools       # rewrites logos/ when an accent changed
   ```

3. If the gallery changed, refresh its goldens from `gallery/` with `flutter test --update-goldens`, and look at
   the images before you commit them.
4. Commit the token file and every generated file together. `ci/tools.sh` fails on a pull request whose
   generated files do not match a fresh run.
5. Record the change under `[Unreleased]` in [CHANGELOG.md](../CHANGELOG.md). Before 1.0, a token or visual
   change is a minor version; see [CONTRIBUTING.md](../CONTRIBUTING.md).

If the contrast gate fails on a value, the value is wrong: change the value, not the gate.

See also: [principles](principles.md), [components](components.md).
