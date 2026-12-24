# Changelog

All notable changes to Bifrost are recorded in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- The token file, `tokens/tokens.json`, and the generator that writes the Dart and CSS outputs from it.
- The contrast gate, which checks every colour pair of both themes and all nine accents against WCAG AA and
  fails CI when one drops under its ratio.
- The CSS output: variables for both themes, one accent file per app, and the bundled Geist and JetBrains Mono
  fonts, exposed to web consumers by the root `package.json`.
- The `bifrost_ui` theme: `BifrostTheme.light` and `BifrostTheme.dark` with the nine `BifrostAccents`, themes
  for the Material components, `BifrostColors`, the type scale and reduced-motion page transitions.
- The shell and layout widgets: `BifrostScaffold`, `BifrostPageHeader`, `BifrostPanel` and the
  `BifrostWindowClass` helpers.
- The content widgets: the empty, loading and error states, `BifrostAdaptiveCollection`, `showBifrostDialog`,
  `BifrostToast`, `BifrostStatusPill` and `BifrostThemeModeControl`.
- The test font loader, `loadBifrostFonts()` in `package:bifrost_ui/testing.dart`.
- The gallery of every component and its golden images, in light and dark at 360, 768 and 1440 px.
- The logo sources: the nine marks as SVG, with small-size variants for Orpheus and Fortuna.
- The icon renderer, which writes every platform icon, a contact sheet per app and the family sheet from the
  logo sources, and Heimdall's rendered set.
- The CI scripts `ci/tools.sh`, `ci/analyze-and-test.sh` and `ci/branch-policy.sh`.
- The documentation: principles, tokens, components, layout, logos and the adoption guide.
