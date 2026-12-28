# Logos

Each app has a mark. The nine share one grammar, so they read as a family and differ in their symbol and
their accent.

![The nine marks](../logos/family.png)

## The grammar

- A 64 x 64 canvas. A tile with corner radius 14, in the colour `color.logoTile` of the token file (a near
  black), in both themes.
- A symbol inside the 12 to 52 box, drawn with strokes of 6 (round caps and joins) or solid shapes of a
  matching weight.
- At most two tones: the app's vivid accent (the dark-mode accent) and white. No gradients, no shadows.
- One idea per mark, simple enough for 16 px.
- A monochrome version of the symbol, for Android's themed icons.

## The nine marks

| App | Mark |
|---|---|
| Heimdall | Bridge: two arcs, the Bifrost |
| Moneta | A temple |
| Fortuna | A wheel: ring, five spokes, white hub |
| Cerberus | A lock with three dots |
| Orpheus | A lyre with three sound bars |
| Alexandria | An A with a shelf |
| Chimera | A code serpent |
| Maestro | A scored M: an M whose turning points are steps |
| Mosaic | Tesserae: four tiles turned 45 degrees, one lit |

## The sources

Everything is drawn in SVG, in `logos/<app>/`. Nothing is drawn outside SVG, and no icon is a hand-edited
raster.

| File | What it is |
|---|---|
| `symbol.svg` | The symbol alone, on a 64 x 64 canvas, without the tile |
| `mono.svg` | The same symbol in one colour, for Android's monochrome layer |
| `symbol-small.svg` | Optional. A simplified drawing used for sizes of 24 px and under, when the main one does not hold. Orpheus, Fortuna, Chimera and Maestro have one |

[`logos/logos.json`](../logos/logos.json) lists each app, the platforms it ships (`web`, `android`, `linux`,
`windows`, `tauri`), whether the renderer draws its set yet (`"render"`), and whether the app needs Android's
notification icon (`"notification": true`, only with `android`; Orpheus does, for its media notification) and
whether it is packaged as MSIX and needs the packager's master logo (`"msix": true`, only with `windows`;
Alexandria and Maestro do). All nine are rendered. An app that ships its desktop builds through Tauri lists
`tauri` in place of `linux` and `windows`, as Mosaic does: Tauri's bundler makes both from the one set.

## What the renderer writes

`npm run icons --prefix tools` (Node, deterministic, SVG rasterised by resvg with no system fonts) writes
`logos/<app>/dist/` for every app with `"render": true`, and `logos/family.png`. For each platform the app
ships:

| Platform | Files in `dist/` |
|---|---|
| Every app | `flutter/mark.png`, `flutter/2.0x/mark.png`, `flutter/3.0x/mark.png` (the in-app tile at 32, 64 and 96 px), and `contact-sheet.png` (every size on light and dark) |
| Web | `web/favicon.svg`, `favicon.png` (32), `favicon-16.png`, `favicon-48.png`, `apple-touch-icon.png` (180), `icons/Icon-192.png`, `icons/Icon-512.png`, and the maskable `icons/Icon-maskable-192.png` and `-512.png` (symbol inside the 80 % safe zone) |
| Windows | `windows/app_icon.ico` with 16, 20, 24, 32, 40, 48, 64 and 256 px |
| Linux | `linux/icon-<size>.png` for 16, 24, 32, 48, 64, 128, 256 and 512, and `linux/icon.svg` |
| Tauri | `tauri/32x32.png`, `tauri/128x128.png`, `tauri/128x128@2x.png` (256 px), `tauri/icon.png` (512 px), and `tauri/icon.ico` with the same sizes as Windows' |
| Android | An adaptive icon: `res/mipmap-<density>/ic_launcher.png`, `ic_launcher_foreground.png` and `ic_launcher_monochrome.png` for mdpi to xxxhdpi, `res/mipmap-anydpi-v26/ic_launcher.xml`, `res/values/ic_launcher_background.xml`, and `play-store-512.png` |
| Android notification | Only for an app marked `"notification": true`: `res/drawable-<density>/ic_notification.png` at 24, 36, 48, 72 and 96 px (mdpi to xxxhdpi) |
| Windows MSIX | Only for an app marked `"msix": true`: `windows/msix-logo.png`, 1240 x 1240 px |

The Android symbol layers keep the symbol inside the 66/108 safe zone. The store icon and
`apple-touch-icon.png` are the square, full-bleed mark: the stores and the OS apply their own mask. Sizes of 24
px and under use `symbol-small.svg` where the app has one.

The notification icon is the symbol's silhouette: every shape white on a transparent ground, because Android
draws only its alpha and tints it. It is seen at 24 dp, so it is drawn from `symbol-small.svg` (from `mono.svg`
when the app has no small drawing), with the symbol's 12 to 52 box on 2 to 22 dp: inside Android's 2 dp margin.
The contact sheet of such an app ends with it at every density, on a light strip (tinted as the system tints
it there) and on a dark one.

The MSIX logo is the master the MSIX packager derives every tile and store asset from. Its largest tile is
1240 px (the 310 px tile at 400 % scale), more than twice the set's largest PNG (512 px), so the master is
drawn at 1240 and the packager never upscales it. It is the same drawing as the `.ico`'s frames: the rounded
tile, edge to edge on a clear ground, with the main symbol (as in the frames above 24 px). The contact sheet
does not show it.

The contact sheet is for pull requests: attach it to show every size at once. Heimdall's is
[here](../logos/heimdall/dist/contact-sheet.png).

![Heimdall's contact sheet](../logos/heimdall/dist/contact-sheet.png)

## Add or change a mark

1. Draw or edit `logos/<app>/symbol.svg` and `mono.svg` (and `symbol-small.svg` if 16 px does not hold).
   Follow the grammar. Use the app's vivid accent from `tokens/tokens.json`.
2. Make sure the app is in `logos/logos.json` with the platforms it ships. Set `"render": true` to have its
   set drawn.
3. Run from the repository root:

   ```bash
   npm ci --prefix tools
   npm run icons --prefix tools
   ```

4. Look at `logos/<app>/dist/contact-sheet.png` and `logos/family.png`.
5. Commit the sources and everything under `logos/` together. `ci/tools.sh` fails when the committed output
   differs from a fresh run.

To change an accent colour, change it in `tokens/tokens.json` (see [tokens.md](tokens.md)) and run the
generator and the renderer.

See also: [adopting.md](adopting.md) for which of these files go where in an app.
