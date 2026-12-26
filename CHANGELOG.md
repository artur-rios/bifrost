# Changelog

All notable changes to Bifrost are recorded in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Moneta's rendered icon set, `logos/moneta/dist/`: the web favicons and icons, the in-app mark for
  Flutter (`flutter/mark.png` at 1x, 2x and 3x) and the contact sheet.
- Fortuna's rendered icon set, `logos/fortuna/dist/`: the web favicons and icons, the Android adaptive
  icon, the Linux icons, the Windows `.ico`, the in-app mark for Flutter (`flutter/mark.png` at 1x, 2x
  and 3x) and the contact sheet.
- Cerberus' rendered icon set, `logos/cerberus/dist/`: the web favicons and icons, the Android adaptive
  icon, the Linux icons, the Windows `.ico`, the in-app mark for Flutter (`flutter/mark.png` at 1x, 2x
  and 3x) and the contact sheet.
- Orpheus' rendered icon set, `logos/orpheus/dist/`: the Android adaptive icon and notification icon,
  the Linux icons, the Windows `.ico`, the in-app mark for Flutter (`flutter/mark.png` at 1x, 2x and 3x)
  and the contact sheet.
- Alexandria's rendered icon set, `logos/alexandria/dist/`: the Linux icons, the Windows `.ico` and MSIX
  logo (`windows/msix-logo.png`, 1240 px), the in-app mark for Flutter (`flutter/mark.png` at 1x, 2x and
  3x) and the contact sheet.
- Android's notification icon in the renderer: an app marked `"notification": true` in
  `logos/logos.json` gets `android/res/drawable-<density>/ic_notification.png` at 24 to 96 px, the small
  symbol all white inside the 2 dp margin, shown on a light and a dark strip of its contact sheet.
- The MSIX logo in the renderer: an app marked `"msix": true` in `logos/logos.json` gets
  `windows/msix-logo.png`, the `.ico`'s rounded tile at 1240 px, the master the MSIX packager derives
  every tile from.

## [0.1.0] - 2026-12-25

### Added

- The token file, `tokens/tokens.json`, and the generator that writes the Dart and CSS outputs from it. The
  loader rejects unknown keys, and the generator writes nothing unless every output renders.
- The contrast gate, which checks the colour pairs of the token file in both themes and for all nine accents
  against WCAG AA, the focus overlay among them, and fails CI when one drops under its ratio.
- The CSS output: variables for both themes, the sizes and the focus overlay, one accent file per app, and
  the bundled Geist and JetBrains Mono fonts, exposed to web consumers by the root `package.json`.
- The `bifrost_ui` theme: `BifrostTheme.light` and `BifrostTheme.dark` with the nine `BifrostAccents`, themes
  for the Material components, `BifrostColors`, the type scale in every `TextTheme` slot,
  `BifrostTextStyles` for the mono and strong body styles, and reduced-motion page transitions. Focus is an
  accent ring outside buttons, chips and segmented controls, an accent outline on fields, and a focus
  overlay on toggles, rows, tabs, menus and navigation items, which the contrast gate holds at 3:1 against
  the background, surface and ground tones.
- The shell and layout widgets: `BifrostScaffold`, `BifrostPageHeader`, `BifrostPanel`, the
  `BifrostWindowClass` helpers and `BifrostWindowClassScope`, through which an app's own window-class
  boundaries reach every shared widget. From medium up the app bar is a display toolbar, except in a window
  whose visible height is under `BifrostSizes.shortWindow`, where it keeps its standard form.
- The page inset, the horizontal padding of a page's content per window class (16, 24 and 40 px), as the
  size tokens `pageInsetCompact`, `pageInsetMedium` and `pageInsetExpanded`, the CSS variables
  `--bf-size-page-inset-*`, and `bifrostPageInset(windowClass)` and `context.bifrostPageInset` in Dart.
- The `container` neutral tone (`#e4e4e4` light, `#262626` dark), as `BifrostColors.container` and
  `--bf-container`: the fill of what sits on a card, one step past the card in both themes. The tonal button,
  the colour scheme's container roles, the elevated button, the search bar, a switch's track when off, a
  selected list tile, the neutral status pill and the empty state's icon disc use it.
- `BifrostScaffold` lines the app's `AppBar` up with the page inset in every window class, the standard
  toolbar of a compact or short window included: the title, or the leading glyph, starts at the inset and
  the last action's glyph ends at it. It gives the toolbar a 48 px leading box and moves the whole row in
  on both sides; an `AppBar` that sets its own `titleSpacing`, `leadingWidth` or `actionsPadding` keeps it.
- The content widgets: the empty, loading and error states, `BifrostAdaptiveCollection`, `showBifrostDialog`
  with `showBifrostDialogRoute` and `BifrostDialogLayout` for dialogs whose actions follow their content,
  `BifrostToast`, `BifrostStatusPill` and `BifrostThemeModeControl`, which marks the chosen mode with a
  filled glyph and the others with outlined ones, so the choice shows without colour and under focus.
- The test font loader, `loadBifrostFonts()` in `package:bifrost_ui/testing.dart`, and the generated CSS as
  Dart strings in `package:bifrost_ui/static.dart`.
- The package's `LICENSE`, carrying Bifrost's licence and both font licences for Flutter's licence registry.
- The gallery of every component and its golden images, in light and dark at 360, 768 and 1440 px, with the
  open dialogs, sheet, toast and menu and the focus states at 360 and 1440 px, and a one-destination shell.
- The logo sources: the nine marks as SVG, with small-size variants for Orpheus and Fortuna.
- The icon renderer, which writes every platform icon, a contact sheet per app and the family sheet from the
  logo sources, and Heimdall's rendered set.
- The CI scripts `ci/tools.sh`, `ci/analyze-and-test.sh` and `ci/branch-policy.sh`.
- The documentation: principles, tokens, components, layout, logos and the adoption guide.

[Unreleased]: https://git.techcraftsmen.net/artur-rios/bifrost/compare/0.1.0...HEAD
[0.1.0]: https://git.techcraftsmen.net/artur-rios/bifrost/src/tag/0.1.0
