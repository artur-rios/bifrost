# Bifrost

[![License: Attribution](https://img.shields.io/badge/License-Attribution-blue.svg)](LICENSE)

One design system for nine apps: Heimdall, Moneta, Fortuna, Cerberus, Orpheus, Alexandria, Chimera,
Maestro and Mosaic. The same neutrals, type, spacing and components everywhere; one accent colour and one
logo per app.

Named after the rainbow bridge that links the nine realms.

## Status

Version 0.3.0, released on 2026-12-28 (tag `0.3.0`). The first release, 0.1.0 (tag `0.1.0`), laid the whole
foundation: the tokens and the generator, the contrast gate, the Flutter package, the CSS, the gallery with its
goldens, the nine logo sources and Heimdall's rendered icon set. 0.2.0 added the link button, the page bar for a
screen that owns its `Scaffold`, and Moneta's icon set, and fixed the shell. 0.3.0 adds the shell's footer, a shell
for an app whose navigation is its own widget, the slider theme, a dialog that can refuse to close, and the icon
sets of Fortuna, Cerberus, Orpheus, Alexandria and Chimera; see [CHANGELOG.md](CHANGELOG.md).
The pilot is Heimdall's UI. The design is in
[docs/superpowers/specs/2026-12-24-bifrost-design.md](docs/superpowers/specs/2026-12-24-bifrost-design.md).

## What it is

- `tokens/tokens.json` is the one source of colour, type, spacing, radius, shadow, motion, breakpoints and
  sizes. Everything below is generated from it or checked against it.
- `bifrost_ui` is a Flutter package: light and dark `ThemeData` built from an app's accent, a few shared
  widgets, and the bundled fonts.
- The CSS is the same tokens as variables, for the web.
- Each app has a logo drawn as SVG, and a script renders every platform icon from it.

## Layout

```
tokens/             tokens.json, the one token file
tools/              Node scripts: the generator, the contrast gate and the icon renderer (with their tests)
packages/bifrost_ui/ the Flutter package (theme, shared widgets, fonts, test font loader)
css/                generated CSS variables, per-app accents and the bundled fonts
logos/              SVG sources per app, logos.json, and the rendered icons in <app>/dist
gallery/            a Flutter app of every component; its tests are the golden images
ci/                 the scripts CI runs
docs/               the system written down; docs/mockups and docs/superpowers hold the design work
package.json        exposes css/ to web consumers
```

## Run the checks

Node 24 or later and Flutter 3.50.4 on your PATH, from the repository root, one after the other:

```bash
ci/tools.sh              # generator tests, contrast gate, regenerate, fail if a generated file is stale
ci/analyze-and-test.sh   # format, analyze and test the package, then the gallery's goldens
```

`FLUTTER_SDK_DIR=/path/to/flutter ci/analyze-and-test.sh` uses an SDK you already have instead of downloading
one. To change a token or a logo, see [docs/tokens.md](docs/tokens.md) and [docs/logos.md](docs/logos.md).

## Documentation

- [Principles](docs/principles.md): the five ideas behind every choice.
- [Tokens](docs/tokens.md): the groups, where to read the values, how to change one.
- [Components](docs/components.md): what the theme covers and each shared widget, with an example.
- [Layout](docs/layout.md): window classes and how navigation, tables, dialogs and toasts adapt.
- [Logos](docs/logos.md): the grammar, the nine marks, the renderer.
- [Adopting](docs/adopting.md): how to put an app on Bifrost, Flutter or web.

The mockups the design refers to are in [docs/mockups](docs/mockups): download the two HTML files and open them
in a browser. `directions.html` shows the three directions that were considered (direction A, "Stage", was
picked) and `accents-and-logos.html` shows each app's accent and the logo family at real sizes.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[Artur Rios Attribution License](LICENSE).
