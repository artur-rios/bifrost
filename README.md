# Bifrost

[![License: Attribution](https://img.shields.io/badge/License-Attribution-blue.svg)](LICENSE)

One design system for nine apps: Heimdall, Moneta, Fortuna, Cerberus, Orpheus, Alexandria, Chimera,
Maestro and Mosaic. The same neutrals, type, spacing and components everywhere; one accent colour and one
logo per app.

Named after the rainbow bridge that links the nine realms.

## Status

Design stage. Nothing is built yet. The design is in
[docs/superpowers/specs/2026-12-24-bifrost-design.md](docs/superpowers/specs/2026-12-24-bifrost-design.md).

The mockups it refers to are in [docs/mockups](docs/mockups): download the two HTML files and open them in
a browser.

- `directions.html`: the three visual directions that were considered. Direction A, "Stage", was picked.
- `accents-and-logos.html`: each app's accent on its main screen in light and dark, and the logo family at
  real sizes.

## What it will hold

- `tokens/`: the one source of colour, type, spacing, radius, elevation, motion and breakpoints.
- `packages/bifrost_ui/`: the Flutter package generated from the tokens (light and dark themes, shared
  widgets, fonts).
- `css/`: the same tokens as CSS variables, for Mosaic.
- `logos/`: each app's logo as SVG, and every platform icon rendered from it by a script.

## License

[Artur Rios Attribution License](LICENSE).
