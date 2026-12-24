# Bifrost: one design system for nine apps

Date: 2026-12-24. Status: draft for the owner's approval.

## Why

Nine apps were each themed alone. Most are a Material seed colour with defaults; two share a theme by
copy; five still ship Flutter's placeholder icon. Nothing says they come from the same hand. The owner
wants them to look like one family: coherent, modern, accessible, with each app keeping its own identity
through one accent colour and its own logo.

Bifrost is the shared design system that makes that true and keeps it true: one source of tokens, one
Flutter theme package, one CSS output for Mosaic, one logo family with a script that renders every icon.

## Goals

1. A design system with principles, tokens, a component set, responsive layout rules and a logo family,
   in its own repository (`artur-rios/bifrost`).
2. Tokens kept in one file that generates two outputs: a Flutter package (`bifrost_ui`: light and dark
   `ThemeData` plus shared widgets) and CSS variables for Mosaic.
3. Every app rebuilt on it, one app per pull request into `develop`: its look, its logo, its full icon set.
4. Light and dark both designed. Follow the system by default; a switch in each app.
5. Responsive from a 360 px phone to a large desktop, for the apps that run on phones.
6. Every colour pair meets WCAG AA in both themes, enforced by a script in CI.

## Non-goals

- No API, data or flow changes. No new navigation, screens or settings beyond the theme switch.
- No change to user-facing text or translations, widget Keys or test ids, unless listed under
  "The owner's answers" below.
- No change to app ids, package names or bundle identifiers.
- No own component library replacing Material widgets (see Approaches).
- macOS and iOS icons: no app targets them.
- `mosaic-ui/apps/cli`.

## Anti-goals

These would make the work a failure even if it shipped:

- Nine clones: apps that lose their identity. The accent and the logo must carry it.
- A token value typed by hand into an app. Colours, type and spacing come from the package or the CSS.
- A raster-only logo, or an icon whose origin is not an SVG in this repository.
- An existing test deleted or weakened to make the redesign pass. Tests that pin a colour or a golden
  are updated for the intended change and named in the pull request.
- Flutter or Tauri placeholder icons left anywhere.

## Constraints

- All Flutter apps import `package:material_ui/material_ui.dart` (`material_ui ^1.11.0`), not
  `package:flutter/material.dart`. Flutter 3.50.1 (Maestro 3.50.0). `bifrost_ui` does the same.
- Cerberus, Chimera and Mosaic forbid font CDNs and third-party font requests (CI checks, CSP
  `font-src 'self'`). Fonts are bundled.
- The owner's machine limits: one heavy build or test suite at a time (6 CPUs, 8 GB).
- `develop` and `main` are protected; work goes through `feature/*` branches and pull requests; the owner
  approves every merge; pull requests that touch `yggdrasil.yml` or a `Jenkinsfile` are merged by the owner.
- Commits and pull requests follow each repository's CONTRIBUTING and the owner's rules (Conventional
  Commits, CHANGELOG entry under `[Unreleased]`, tests first, Given-When-Then names).
- A pub or npm git dependency must need no credential in CI. (Corrected during the pilot: Forgejo
  refuses anonymous fetches, so the dependency names the public GitHub mirror, as fortuna-ui does for
  fortuna-api. See Repository and tooling.)

## Approaches

How the system reaches the apps. The owner picked **A**.

- **A. Theme-first (picked).** `bifrost_ui` builds `ThemeData` from the tokens and themes every Material
  component. It adds shared widgets only where Material has nothing. Each app swaps its theme for the
  package's with its accent. Existing widgets stay in the tree, so Keys, finders and tests survive and
  each pull request stays reviewable.
- **B. Own component library.** Apps migrate to Bifrost's own buttons, fields and tables. Tightest
  consistency, but it replaces thousands of widgets per app (Chimera's tests look up about 1,900 keys),
  with far larger pull requests and real risk to "existing tests must pass".
- **C. Tokens only.** The package ships values and each app builds its own theme. Lightest, but nine
  themes drift again, which is today's problem.

Consequence of A that the builder must hold to: a shared widget wraps or composes the Material widget an
app already uses (`NavigationBar`, `NavigationRail`, `DataTable`, `SnackBar`, `AlertDialog`), it does not
replace it with a look-alike, so tests that find by type or Key keep passing.

## What was decided, as decided

The owner's own decisions: the direction (Stage), the nine accents, the nine marks, the black tile,
approach A, the repository and its name. Everything else here is Claude's call, most of it listed to the
owner on 2026-12-24 without objection; it is the owner's to correct when reading this.

### Visual direction: Stage

The owner picked direction A of three ("Stage"): content-first, bold hierarchy, one confident accent,
floating panels on a quiet ground. Mockups: `docs/mockups/directions.html` and
`docs/mockups/accents-and-logos.html` (sources in `docs/mockups/src/`; `mock.css` rules under `.d-a` and
`apps.css` are the reference for sizes; open the HTML files in a browser). The mockups are the reference
for the look. Where this document and a mockup disagree, this document wins; where neither says, the
builder decides in the spirit of the mockups.

Principles:

1. **Content first.** Chrome is quiet; the page title is the loudest thing on the screen.
2. **One accent.** The accent marks the primary action, the selected item and focus. Nothing else is
   coloured except the four semantic colours, used only for their meaning.
3. **Flat, by tone.** Surfaces separate by tone and a 1 px border. Only things that float above the
   page (menus, dialogs, toasts) cast a shadow.
4. **Same bones everywhere.** Same neutrals, type, spacing, radius and motion in all nine apps.
5. **Accessible by construction.** AA contrast is checked by a script, targets are 48 px on touch,
   focus is always visible, motion respects the reduced-motion setting.

### Colour tokens

Neutrals, the same in every app:

| Role | Light | Dark | Use |
|---|---|---|---|
| `ground` | `#ececec` | `#000000` | The gap behind floating panels |
| `background` | `#ffffff` | `#121212` | Panels: page, sidebar |
| `surface` | `#ffffff` | `#1b1b1b` | Cards on a panel (light mode separates cards with `raised` or a border) |
| `raised` | `#f0f0f0` | `#262626` | Selected nav item, search field, chips, cards in light |
| `hover` | `#f6f6f6` | `#1c1c1c` | Row and item hover |
| `container` (as built: added because a fill in `raised` vanished on a light card, which is `raised`) | `#e4e4e4` | `#262626` | Fills that sit on a card: the tonal button, the container roles, a neutral pill, the search field, a selected row |
| `border` | `#e2e2e2` | `#2c2c2c` | Dividers, card borders |
| `fieldBorder` | `#858585` | `#7c7c7c` | Input outlines (3:1 against the panel) |
| `text` | `#0a0a0a` | `#ffffff` | Primary text |
| `muted` | `#5c5c5c` | `#b3b3b3` | Secondary text |

Semantic colours:

| Role | Light | Dark |
|---|---|---|
| `success` | `#15754a` | `#4cc38a` |
| `warning` | `#855600` | `#f0b54a` |
| `error` | `#b3261e` | `#f28b82` |
| `info` | `#1c5fa6` | `#7db3f5` |
| `onError` (text on an error fill) | `#ffffff` | `#1a0b0a` |

Semantic colours are global constants, the same in every app, never overridden per app (Claude's call).
Three accents sit close to one of them: Fortuna's gold to warning, Moneta's mint to success, Heimdall's
blue to info. That is accepted, with one rule that keeps them apart: a status is never colour alone. It
always carries its icon and a text label (status pill, banner, field message), and the accent is never
used to mean a status.

Accent model. Each app has one accent with two values: a deep one for light mode (fills carry white
text; it is also readable as text on white) and a vivid one for dark mode (fills carry near-black
`#0b0b0b` text). The vivid value is also the logo colour.

| App | Accent | Light | Dark |
|---|---|---|---|
| Heimdall | Bifröst blue | `#1459b3` | `#62b0ff` |
| Moneta | Mint green | `#0d6e45` | `#3ddc84` |
| Fortuna | Fortune gold | `#855800` | `#f4bf3a` |
| Cerberus | Underworld violet | `#7438c2` | `#c08cff` |
| Orpheus | Stage rose | `#b31e62` | `#ff6fa8` |
| Alexandria | Terracotta | `#a3431c` | `#f08a5d` |
| Chimera | Acid lime | `#4a6a00` | `#b5e34a` |
| Maestro | Concert indigo | `#4a48c8` | `#9f9dff` |
| Mosaic | Glass teal | `#0a6a68` | `#40d4d0` |

All nine accents live in the token file, so the contrast check covers them and the icon script can use
them. An app selects its own by name.

Contrast gate (a script in `tools/`, run in CI): for both themes and every accent, text on every surface
it can sit on, accent as text on `background`/`surface`/`raised`, on-accent on accent, each semantic
colour as text and as fill, at 4.5:1; `fieldBorder` and focus rings at 3:1. The mock's
`check-accents.cjs` and `build.mjs` show the pairs checked so far (all pass).

### Typography

- Interface: **Geist** (weights 400, 500, 600, 700, 800). Code and identifiers: **JetBrains Mono**
  (400, 500). Both OFL 1.1, bundled in the package and in the CSS output, licence files included. No CDN.
  This replaces Roboto as the interface font (Cerberus and Chimera keep Roboto bundled as a fallback, see
  the per-app table).
- Scale (size/line height, weight, tracking):

| Style | Expanded | Compact | Weight | Tracking |
|---|---|---|---|---|
| Display (page title) | 52/52 | 34/36 | 800 | -0.04em |
| Headline (dialog and section title) | 21/28 | 21/28 (as built; a static text theme cannot vary by window class) | 800 | -0.02em |
| Title (card title, list primary) | 15.5/22 | same | 700 | -0.01em |
| Body | 15/22 | same | 400 | 0 |
| Body strong (nav, buttons) | 15/22 | same | 600 to 700 | 0 |
| Small (helper, captions, pager) | 13.5/20 | same | 400 | 0 |
| Label (table headers, overlines) | 12/16, uppercase (as built: not uppercased; a text style cannot change case, and the package does not rewrite an app's strings) | same | 700 | 0.07em |
| Mono | 13/20 | same | 400 | 0 |

  Medium windows use a display size between the two (40/42). Maestro keeps a compact scale (see
  Density).

### Spacing, radius, elevation, motion

- Spacing: a 4 px base. Steps 4, 8, 12, 16, 20, 24, 32, 40, 56.
- Radius: fields 8, cards and panels 12, dialogs 16, covers and thumbnails 8, pill (999) for buttons,
  search, chips, segmented controls and toasts.
- Elevation: level 0 for everything on the page; level 1 for menus and popovers; level 2 for dialogs,
  sheets and toasts. Shadows are soft and neutral; in dark mode floating things also step one tone up.
- Motion: 120 ms for hover and press, 200 ms for small enters and exits, 320 ms for sheets and page
  changes; one standard easing `cubic-bezier(0.2, 0, 0, 1)`. With reduced motion set, transitions
  become instant or a plain fade.
- Focus: every interactive element shows a visible keyboard-focus state with at least 3:1 contrast
  against what is around it. The exact form is a 2 px accent ring, offset 2 px: used in the CSS output
  and wherever a Material component theme can draw it (buttons, fields, chips, segmented controls).
  Where Material only offers its focus overlay (list tiles, checkboxes, switches, navigation items,
  rows), the overlay is tuned to pass 3:1 instead. Widgets are not wrapped in every app to force a ring
  (Claude's call: it would work against approach A).
  As built in 0.1.0: buttons and chips draw the offset ring; a field shows focus as the 2 px accent
  outline on its own edge (its label sits on the outline, so there is no offset ring); a segmented
  control draws the ring round the whole control and the overlay on the focused segment (Material
  fixes the segments' shape); the overlay is the `focusOverlay` token, gated at 3:1 against
  `background`, `surface` and `ground`. Muted text on a focused row is below 4.5:1 while it is focused.

### Density and targets

- Comfortable (default): controls 44 px high with mouse and keyboard, 48 px on touch platforms and in
  compact windows; list and table rows 60 px; nav items 46 px. Every touch target is at least 48 × 48
  even when the visible control is smaller.
- Compact (Maestro only, which is compact today): controls 32 to 36 px, rows 36 to 40 px, type one step
  smaller. Same tokens otherwise.

### Breakpoints and how layouts adapt

| Class | Width | Navigation | Tables | Dialogs |
|---|---|---|---|---|
| Compact | under 600 | Bottom bar, at most 5 items; more go behind a "More" item (4 and "More") or the app's existing drawer | Cards, one per row | Full-screen sheet; short confirmations as a bottom sheet |
| Medium | 600 to 1023 | Rail (icons with labels) | Table, less important columns hidden | Centred dialog, max 560 wide |
| Expanded | 1024 to 1439 | Sidebar 272 wide, a floating panel | Full table | Centred dialog |
| Wide | 1440 and up | Sidebar; content column capped (1200 for lists, 960 for forms and reading) | Full table | Centred dialog |

- Panels float on `ground` with an 8 px gap and radius 12 from medium up. In compact windows the page
  is edge to edge and the gap disappears.
- Lists: the same row in every class; secondary columns drop into a second line in compact.
- Forms: one column, max 560 wide, label above the field, helper or error below. Two short related
  fields may share a row from medium up. The primary button is full width in compact.
- Toasts: a pill at the bottom centre; above the bottom bar in compact.
- An app keeps the boundary its tests already pin when it differs by a pixel or a tier (Heimdall treats
  exactly 1024 as medium; Fortuna switches once at 840; Alexandria has 1024/1280/1600). Moving an app's
  boundary is allowed only when no flow changes and its tests are adjusted for the intended layout
  change; otherwise keep it and say so in the pull request.
- Desktop-only apps (Alexandria, minimum window 1024 × 640; Maestro, 900 × 640) adapt down to their
  minimum window, not to 360 px.

### Components

Delivered through `ThemeData` (component themes), all in both themes: buttons (primary filled pill,
secondary outlined pill, text, destructive, icon; medium and small), text fields and selects, checkbox,
radio, switch, segmented control, chips, search field, lists and list tiles, data tables, cards, dialogs
and sheets, app bar, navigation bar, rail and drawer, tabs, menus, tooltips, snack bars (toasts),
progress indicators, dividers, badges, scrollbars.

Shared widgets, only where Material has nothing (names are the builder's):

- Adaptive shell: sidebar, rail or bottom bar from one list of destinations, built on the Material
  navigation widgets, with the floating-panel layout. Apps adopt it only where they already have an
  equivalent shell (Heimdall, Fortuna, Orpheus, Alexandria); it must accept the app's own Keys.
- Page header: title, optional subtitle, actions.
- State views: empty, loading (skeleton or progress), error with a retry action.
- Adaptive collection: table from medium up, cards in compact.
- Adaptive dialog: dialog from medium up, full-screen sheet in compact.
- Toast helper on top of `SnackBar`.
- Theme-mode control: System, Light, Dark as a segmented control. The app keeps its own persistence.
- Status pill (success, warning, error, info, neutral).

Icons inside the apps are not replaced (Claude's call). The apps use Material Icons and their tests
find about 185 of them by icon; the mockups' thin line icons are illustration only. The theme sets icon
size and colour; no app swaps one icon for another or normalises filled to outlined in this work.
Mosaic keeps its own icons.

App bars stay. Where an app has an `AppBar` (Heimdall's holds the title, back, page actions, theme
toggle and sign-out), it is kept and restyled as a flat toolbar on the content panel with the page title
in the Display style from medium up; it is not dissolved into the page. The mockups show the result,
not a removal.

A gallery app in the repository shows every component in both themes at each breakpoint; it is also what
the component golden tests render.

### Theme switch

Every app follows the system by default and offers System, Light and Dark.

- Heimdall, Fortuna, Alexandria, Orpheus, Maestro, Cerberus and Mosaic already have a switch and keep it
  where it is, restyled.
- Moneta has no settings screen: the switch goes in its header beside the language switch (Claude's call; put to the owner, no objection).
- Chimera's spec allows only light or dark, default light. System is added as the default and the spec
  is amended in Chimera's pull request (Claude's call; put to the owner, no objection).

### Logo family

Grammar, shared by all nine:

- Canvas 64 × 64. Tile with corner radius 14, colour `#0a0a0a` (the black tile, in both themes).
- Symbol inside the 12 to 52 box, drawn with strokes of 6 (round caps and joins) or solid shapes of
  matching weight. At most two tones: the app's vivid accent and white. No gradients, no shadows.
- One idea per mark, taken from the app's name or purpose, simple enough for 16 px.
- A monochrome version of each symbol for Android's themed icons.

Picked marks (geometry in `docs/mockups/src/logos.js`, ids in brackets):

| App | Mark | Today's logo |
|---|---|---|
| Heimdall | Bridge: two arcs, Bifröst [`bridge`] | Replaced (shield and keyhole said "vault") |
| Moneta | Temple of Moneta [`temple`] | Flutter placeholder |
| Fortuna | Wheel: ring, five spokes, white hub [`wheel`] | Flutter placeholder |
| Cerberus | Three-dot lock [`lock`] | Flutter placeholder |
| Orpheus | Lyre with three sound bars [`lyre`] | Refined (five thin strings blurred below 32 px) |
| Alexandria | A with a shelf [`ashelf`] | Idea kept, redrawn flat |
| Chimera | Code serpent [`code`] | Flutter placeholder |
| Maestro | Scored M: an M whose turning points are steps [`nodes`] | Replaced by the owner's pick |
| Mosaic | Tesserae: four tiles turned 45°, one lit [`diamond`] | Replaced (four coloured squares read as Microsoft's) |

The Scored M's white strokes are thin at 16 px: thicken them in the final drawing (builder's call how,
within the grammar). A mark may carry a simplified drawing for sizes of 24 px and under when the main
one does not hold; the pipeline supports that override.

### Icon pipeline

- Sources are SVG in `logos/<app>/`: the full mark, the symbol alone (adaptive foreground and maskable),
  and the monochrome symbol. Nothing is drawn outside SVG.
- One script in `tools/` renders every platform file from those sources, deterministically (resvg), into
  `logos/<app>/dist/`, committed. CI fails when the committed output differs from a fresh run.
- Only for the platforms each app ships:

| Platform | Files |
|---|---|
| Web | `favicon.svg`, PNG fallback (32, plus 16 and 48), `apple-touch-icon` 180, PWA 192 and 512, maskable 192 and 512 (symbol inside the 80% safe zone) |
| Windows | `.ico` with 16, 20, 24, 32, 40, 48, 64, 256 |
| Linux | PNG 16, 24, 32, 48, 64, 128, 256, 512 and the scalable SVG |
| Android | Adaptive icon (background colour, foreground and monochrome layers, symbol inside the 66/108 safe zone), legacy PNGs for each density, 512 store icon; notification icon where the app has one (Orpheus) |
| Tauri (Mosaic) | The `src-tauri/icons` set and the committed Android project's launcher icons |

| App | Web | Android | Linux | Windows |
|---|---|---|---|---|
| Heimdall, Fortuna, Cerberus | yes | yes | yes | yes |
| Moneta | yes | | | |
| Chimera | yes | | yes | yes |
| Orpheus | | yes | yes | yes |
| Alexandria, Maestro | | | yes | yes |
| Mosaic | yes (PWA) | yes | yes | yes |

- The script also writes a contact sheet per app (every size on light and dark) for the pull request.
- Each app's pull request copies its `dist` files into the app at the platform's paths, wires up what
  is missing (a Linux window and desktop icon for Heimdall, Fortuna and Chimera; web manifest colours),
  and removes the app's own icon generator where it has one (Alexandria, Orpheus, Maestro) so there is
  one source. App ids, package names and bundle identifiers do not change.
- In-app logo (sidebar brand, sign-in): the same mark, from the same sources.

### Repository and tooling

```
tokens/            the one token file (colour, type, spacing, radius, elevation, motion, breakpoints, accents)
tools/             Node scripts: generate Dart and CSS from tokens, contrast gate, icon rendering
packages/bifrost_ui/   Flutter package: generated tokens, ThemeData light and dark, shared widgets, fonts
css/               generated CSS variables (light, dark, per-app accent) and the fonts, for Mosaic
logos/<app>/       SVG sources and generated icons
gallery/           Flutter app showing every component; target of the golden tests
docs/              the system written down: principles, tokens, components, layout rules, logo grammar, adoption guide
```

- Tooling is Node (one small toolchain for the generator, the contrast gate and the icons). Generated
  Dart, CSS and icons are committed; a CI check regenerates and fails on any difference. Apps need no
  Node.
- Flutter apps depend on the package by git, pinned to a tag:

  ```yaml
  bifrost_ui:
    git:
      url: https://github.com/artur-rios/bifrost.git
      ref: 0.1.0
      path: packages/bifrost_ui
  ```

- Where the pinned tag is fetched: Jenkins checks, the apps' Docker builds (`flutter pub get
  --enforce-lockfile`) and the GitHub-hosted Windows release builds (`release-windows.yml`). None of
  them holds a Forgejo credential, and Forgejo refuses anonymous fetches (found during the pilot; the
  first version of this design assumed otherwise and named the Forgejo URL with an `insteadOf` rewrite
  on GitHub's runners). So the pubspec names the public GitHub mirror, the way fortuna-ui fetches
  fortuna-api, and no workflow rewrites anything. Bifrost is mirrored like the other repositories; an
  app can only be checked by CI once the mirror holds the commit or tag it pins.
- Mosaic takes the CSS and fonts as an npm git dependency pinned to the same tag (a `package.json` at
  the repository root exposing `css/`).
- Versions: semantic, plain tags like the .NET libraries (`0.1.0`). Before 1.0 a visual or token change
  is a minor version. 1.0.0 once all nine apps are on it (owner's call when). Claude cuts `0.x` tags
  (see "The owner's answers").
- CI: a `yggdrasil.yml` in this repository (checks: analyze and test of the package and gallery with
  goldens; generated-files drift with the contrast gate) and a catalog entry in yggdrasil
  (`release: owner-tag`). Both pull requests are merged by the owner; the checks only run after a
  yggdrasil release and the owner's pull on the DevOps Server. Until then the same scripts are run by
  hand (`ci-check`) and the pull request says so.
- Repository scaffolding (README, CONTRIBUTING, CHANGELOG, LICENSE "Artur Rios Attribution License",
  renovate, branch policy) mirrors the owner's other libraries.

### Seeing the screens

- Component goldens in this repository: gallery pages in light and dark at compact, medium and expanded,
  rendered headlessly with the bundled fonts. Goldens are generated in the CI image so they are stable.
- Per app, a screenshot harness (tests in their own tag, not part of the normal run) pumps the main
  screens with fake data at 360 × 760, 768 × 1024 and 1440 × 900 in both themes and writes PNGs. It runs
  on `develop` for "before" and on the branch for "after". It does not assert, except in apps that
  already keep goldens (Alexandria), whose goldens are updated and named in the pull request.
- Checks that need GTK, Xvfb, Playwright or Android run through `ci-check`. Web apps can also be checked
  in a headless browser. If a desktop-only screen cannot be rendered any other way, ask the owner for a
  screenshot.
- Screenshots and the icon contact sheet are attached to the pull request.

### Pilot: Bifrost 0.1.0 and heimdall-ui

What Bifrost 0.1.0 contains (Claude's call): the whole foundation, minus what only a later app needs.

- In: the token file, the generator with both outputs (Dart and CSS), the contrast gate, the bundled
  fonts, light and dark `ThemeData` with every component theme at comfortable density, all the shared
  widgets listed above, the gallery with its goldens, the icon script for web, Windows, Linux and
  Android, the SVG sources of all nine marks (so the family is reviewed as one), the rendered icon set
  of Heimdall, the written documentation, CI files.
- Later 0.x versions, each with the app that needs it: compact density (Maestro), Tauri output and the
  npm packaging proven in a real build (Mosaic), the notification icon (Orpheus), the rendered icon
  sets of the other eight apps (each rendered and reviewed in its app's turn), and any component
  adjustment an app's screens call for.

Scope in heimdall-ui (web, Android, Linux, Windows; English only; 183 test files, no goldens):

- `lib/app/theme.dart` becomes the Bifrost theme with Heimdall's accent; the persisted theme mode and its
  control stay as they are.
- `AppShell` and `AdaptiveScaffold` take the Stage layout (floating sidebar, rail, bottom bar) with the
  same destinations, order, routes and Keys. The `AppBar` stays, restyled. In compact windows a System
  Admin has 8 destinations, all in the bottom bar today: they become the first 4 and "More" (see "The owner's
  answers").
- `adaptive_collection.dart`, page headers, empty, loading and error states, dialogs (sheets in
  compact), forms and toasts restyled through the theme and the shared widgets.
- New logo and the full icon set on all four platforms; web manifest colours; the Linux window icon.
- The static pages (`tool/src/static_pages.dart`, their CSS palette and inline mark) take Bifrost's
  values and the new mark, from the same generated source rather than a typed copy.
- The accessibility tests (`test/a11y/accessibility_test.dart`), web shell tests and static page tests
  keep passing; assertions on the old colours or icon are updated and named.
- CHANGELOG entry; before and after screenshots (light and dark; phone, tablet, desktop); the icon at
  every size.

Then stop. Show the owner the before and after and the icons, and wait for the go before any other app.

### Rollout after the pilot

One app, one plan, one pull request. Order: **moneta-ui** next (checkout first), then, as a proposal for
the owner to confirm after the pilot: fortuna-ui, cerberus-ui, orpheus, alexandria-ui, chimera, maestro,
and mosaic-ui last. Reasons: Fortuna reuses the most from the pilot (same shell pattern, same four
platforms); Cerberus is small; Orpheus and Alexandria share theme code today and are best done back to
back; Chimera and Maestro need the most care with tests; Mosaic is the only CSS consumer.

Known points per app (from the survey; the per-app plan goes deeper):

| App | Watch for |
|---|---|
| moneta-ui | No shell and no settings: theme switch in the header. Checkout: Stripe Payment Element is unthemed (`stripe_bridge_web.dart`), style it through Stripe's appearance options to match both themes. Static home page has its own palette and shows the placeholder icon. pt and en. 229 kebab-case keys. |
| fortuna-ui | 18 destinations, one 840 threshold, content not responsive today. Much duplicated private widgets (`_Notice` 11 times): restyle through the theme, do not refactor beyond what the look needs. fl_chart colours from tokens. `tool/check_boundaries.dart`. |
| cerberus-ui | Only sign-in, challenge and settings exist. Geist becomes the interface font; Roboto stays bundled and registered as the fallback, because Flutter's web engine otherwise fetches it from a CDN and `tool/check_web_bundle.sh` requires it. The check is not rewritten. The same holds for any web app that forbids CDNs (Chimera). |
| orpheus | pt and en. Colour-literal guard test. Icon generator and the hand-made 16 and 32 px artwork replaced by the pipeline; keeps a notification icon. `linux` check takes about 20 minutes. |
| alexandria-ui | Desktop only. Golden tests and a colour-literal guard. `AppSpacing` and `AppRadius` give way to Bifrost tokens. pt and en. |
| chimera | Theme defined inline in `apps/chimera_gui/lib/app.dart`; spec change for System. Home is about 52 buttons whose labels the Playwright specs select: same buttons and labels, laid out as a grid of tool cards. `tool/check_boundaries.dart` allow-lists dependencies: add `bifrost_ui`. en and pt-BR. 11 checks. |
| maestro | Compact density, frameless custom title bar, hand-written scheme and `MaestroThemeTokens`; tests assert token sizes and colours. No translations. |
| mosaic-ui | `theme.css` (2,383 lines, `--mosaic-*` variables) takes its values from Bifrost's CSS; tests and e2e that pin exact colours are updated; `DIAGRAM_COLORS` follows the tokens; header navigation becomes responsive (it cannot fit 360 px today) keeping the link names; an error colour for field errors (they use the accent today); Tauri's default Android icon replaced. |

Translations: where an app has pt and en, any string this work adds (for example "System") is added in
both. No existing string changes.

### The owner's answers (2026-12-24)

Small things outside "look only", put to the owner and answered:

1. **Window titles: yes.** Heimdall, Fortuna, Cerberus and Chimera show their package name as the
   desktop window title (`heimdall_ui`, `fortuna_ui`, `cerberus_ui`, `chimera_gui`). They become the
   app's name (`Heimdall`, ...). The binary name and application id stay.
2. **First commit: allowed once.** Claude pushes the first commit (this document, the mockups, a README
   and the licence) to `main` and creates `develop` from it. Everything after goes through pull requests.
3. **Heimdall's bottom bar: yes.** In compact windows, when a user has more than 5 destinations, the
   bar shows the first 4 and "More", which opens a sheet with the rest in their order; 5 or fewer stay
   as they are. One new word ("More", English) and one sheet. The selected state shows on "More" when
   the current destination is inside it.
4. **Forgejo from GitHub's runners: unknown, so do not rely on it.** Bifrost is mirrored to GitHub like
   the other repositories (the owner's side: the yggdrasil catalog entry brings it). Workflows that run
   on GitHub-hosted runners always rewrite the Forgejo URL to the mirror (see Repository and tooling).
   The first app release must wait until the mirror holds the pinned tag. (Corrected during the pilot:
   the pubspec names the mirror itself, so there is no rewrite; see Repository and tooling.)
5. **Tags: yes.** Claude cuts `0.x` tags of Bifrost as the work needs them, the way the .NET libraries
   are released (CHANGELOG pull request into `develop`, `release/x.y.z` pull request into `main`,
   annotated tag on the merge commit). 1.0.0 stays the owner's call.

Behaviour changes noticed and **not** done, for the owner to decide later:

- Moneta, Cerberus and Chimera have no navigation shell; Chimera's home would be easier with search and
  categories.
- Fortuna's content pages are not responsive beyond the shell; making tables adapt is in scope (layout),
  restructuring pages is not.
- Cerberus keeps its web theme preference in memory only.

## Left to the builder

- The exact mapping from tokens to Material's `ColorScheme` and each component theme; what goes in a
  `ThemeExtension`.
- Names and APIs of the shared widgets and of the generated Dart and CSS.
- The token file's format and the generator's internals.
- Android layers as vector drawables or PNGs; how the in-app mark is shipped (vector or PNG at 1x to 3x).
- npm packaging details for Mosaic; how Renovate tracks the pinned tag.
- The gallery's structure and which pages get goldens.
- The screenshot harness's implementation in each app.
- Fine-tuning sizes within the mockups' intent.
