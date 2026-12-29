# Adopting Bifrost in an app

This is the checklist for putting an app on Bifrost: a Flutter app, or a web app that uses the CSS. The
pilot is Heimdall. The examples pin Bifrost 0.3.0 by the tag `0.3.0`; 0.1.0 was its first release.

## The one rule

An app changes its look through the theme and the shared widgets, never by restyling Material widgets
locally. If a button, field or table does not look right, the fix is a change in this repository, for all
nine apps, not a `style:` or a `ThemeData` override in one of them. The one exception so far is a
destructive button: the theme has no danger style yet, so an app styles its delete buttons itself, from
the tokens and nothing else:

```dart
FilledButton(
  style: FilledButton.styleFrom(
    backgroundColor: BifrostColors.of(context).error,
    foregroundColor: BifrostColors.of(context).onError,
  ),
  onPressed: delete,
  child: const Text('Delete'),
)
```

An app's own colours, sizes and spacing
come from `BifrostColors`, `BifrostSpace`, `BifrostSizes` and the other token classes. An app keeps its
own widgets, keys and tests: Bifrost themes the Material widgets already in the tree.

## Flutter

### 1. The dependency

In the app's `pubspec.yaml`, pinned to a tag:

```yaml
dependencies:
  material_ui: ^1.11.0
  bifrost_ui:
    git:
      url: https://github.com/artur-rios/bifrost.git
      path: packages/bifrost_ui
      ref: 0.3.0
```

The URL is Bifrost's public mirror on GitHub, not Forgejo: Forgejo refuses a fetch without a sign-in, and
neither Jenkins's check containers, the Docker builds nor GitHub's runners hold a credential for it. The
mirror follows Forgejo, so a tag is usable once the mirror shows it.

Then run `flutter pub get`. The package needs Flutter 3.50.0 or later, and the app imports
`package:material_ui/material_ui.dart`, not `package:flutter/material.dart`.

The repository is public, so no credential is needed. The fonts (Geist and JetBrains Mono) are bundled in the
package and declared in its pubspec; the app declares nothing.

### 2. The theme

```dart
import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  ThemeMode mode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: BifrostTheme.light(accent: BifrostAccents.heimdall),
      darkTheme: BifrostTheme.dark(accent: BifrostAccents.heimdall),
      themeMode: mode,
      home: const HomePage(),
    );
  }
}
```

Use your own app's accent: `BifrostAccents.moneta`, `.fortuna`, `.cerberus`, `.orpheus`, `.alexandria`,
`.chimera`, `.maestro` or `.mosaic`. The default is to follow the system; offer System, Light and Dark with
`BifrostThemeModeControl` and keep the choice in your own storage. See [components.md](components.md).

The theme covers sliders: remove a `SliderTheme` an app wraps around its `Slider`s (its track height, thumb
and overlay radii and colours), and the slider takes the shared look, with a target of 48 px.

An app that bundles a font of its own for the glyphs neither Geist nor JetBrains Mono has (an emoji font, a
script's font) names its families in `fontFamilyFallback`, on both themes. On the web a glyph no font of the
page has is fetched from a CDN when it is drawn: an app that cannot allow the fetch (it works offline, or its
tests forbid a network request) must name them. Every text style of the theme then falls back to Bifrost's
JetBrains Mono first and to the app's families after it, used exactly as given (the family names of the
app's own `pubspec.yaml`, or a platform's), never prefixed with Bifrost's package:

```dart
const fallback = <String>['Noto Color Emoji'];

MaterialApp(
  theme: BifrostTheme.light(
    accent: BifrostAccents.chimera,
    fontFamilyFallback: fallback,
  ),
  darkTheme: BifrostTheme.dark(
    accent: BifrostAccents.chimera,
    fontFamilyFallback: fallback,
  ),
  // …
)
```

An app that gives none, the default, draws as before. The theme's styles name Bifrost's own families in full
(`packages/bifrost_ui/Geist`) and carry no `package`, so a family an app gives one of them with
`copyWith(fontFamily:)` is used as given too, and such a style is not `==` to a hand-built `TextStyle` with
`package: 'bifrost_ui'` (compare `fontFamily` instead). `BifrostTextStyles.mono` and `.bodyStrong` are
built outside any theme and fall back to the mono alone, and a style's own fallback replaces the theme's:
where the app sets text in one of them, it adds its families after the style's own:

```dart
final mono = BifrostTextStyles.mono.copyWith(
  fontFamilyFallback: [
    ...?BifrostTextStyles.mono.fontFamilyFallback,
    ...fallback,
  ],
);
```

### 3. The shell and the shared widgets

Where the app has its own scaffold with navigation, move it onto `BifrostScaffold`. Which shell depends on
the navigation:

- Navigation that is a fixed list of places (an icon and a label each) takes the default constructor, passing
  each existing key through `BifrostDestination.key`.
- Navigation that is a list that grows (an entry per library), has groups or a divider, or has entries with
  badges or menus of their own takes `BifrostScaffold.withNavigation`. The app keeps its widget and its width
  (`navigation:`, `navigationWidth:`), passes its brand as `brand:` rather than at the head of its widget, and
  styles its entries from the theme and the tokens: `BifrostSizes.navItem` for a row with its label beside
  the icon, the selected entry on `BifrostColors.container`. The shell draws it in a floating panel at every
  window size and never folds it into a bottom bar, so it is for an app whose window is never compact (a
  desktop app with a minimum size). See [components.md](components.md#an-apps-own-navigation).

Use `BifrostPageHeader`, the state views, `BifrostAdaptiveCollection`,
`showBifrostDialog` (or `showBifrostDialogRoute` with `BifrostDialogLayout` for a dialog whose actions
follow its content), `BifrostToast` and `BifrostStatusPill` where the app has an equivalent. They are all in
[components.md](components.md).

A form that must not close while it works (a tag editor writing files, a restore) wraps its
`BifrostDialogLayout` in `PopScope(canPop: !busy)`, passes `canClose: !busy` to the layout and
`barrierDismissible: false` to `showBifrostDialogRoute`. The back and the close button then do nothing while
it writes; the barrier, the sheet's drag and Escape never close it, busy or not, so its Cancel is the way out
when idle. The `PopScope` alone is not enough for the sheet's drag on every Material library (material_ui
1.11.x pops a dragged sheet outright), one more reason for `barrierDismissible: false`. It closes itself with
`Navigator.pop(context, result)`. A line that must be seen without scrolling (a refusal, a progress line) is
the layout's `notice:`, pinned above the actions and read out by a screen reader when it changes. See [components.md](components.md#a-form-that-must-not-close-while-it-works).

An inline action on a keyline, a "Change details" beside a heading or a row of actions under a card's
text, is a `BifrostLinkButton`: its label starts at the leading edge of its own box, so it lines up with the
text above it, and the whole box taps (at least 48 by 48 on touch). Do not pull a `TextButton` into line with
a negative offset or a padding of the app's own: the label moves, but its hit area and its highlight stay
where they were. A dialog's actions and a toolbar keep `TextButton`; there its padding is part of the
layout.

An app whose screens each build their own `Scaffold(appBar: AppBar(…))` inside the shell's `body` keeps
them, gives the shell no `appBar:`, and writes `appBar: bifrostPageBar(context, AppBar(…))` in each screen's
`build`, with that `build`'s `context` (it is under the shell): the bar is then lined up and sized as the
shell's own would be. Pad the screen's content by `context.bifrostPageInset`, as with the shell's own bar. See
[components.md](components.md#when-a-screen-owns-its-bar).

An app with a bar it keeps under every page, a music player's playback bar for one, passes it as
`BifrostScaffold`'s `footer:` rather than stacking it with its own navigation in a `bottomNavigationBar`.
The shell puts it above the bottom bar in a compact window and in a panel of its own under the rail and the
content from medium up, keeps its State when the window changes class, and floats snack bars above it. The
footer sets its own height and paints no background: drop the bar's own `Material` or colour, and the
`Divider` the app drew between it and the navigation, since the shell draws that line. See
[components.md](components.md#a-footer).

An app that keeps window-class boundaries of its own passes its class to `BifrostScaffold` as
`windowClass:`; the scaffold publishes it in a `BifrostWindowClassScope`, so the header, the collections and
the dialogs follow it. Text set in a monospace family becomes `BifrostTextStyles.mono`.

From the medium window class up (600 px wide when the scaffold reads the width) the shell nests two
`Scaffold`s: the outer one holds the rail and the panel, the inner one, in the panel, the app bar, the body
and the floating action button. `Scaffold.of` from the body reaches the inner one; a snack bar
(`BifrostToast` included) shows in the outer one: at the bottom of the window, above the footer when there is
one, centred on the window rather than on the panel. Below the medium class there is one `Scaffold`.

The shell sets the status bar's style (its icons dark on the light theme, light on the dark one) for what it
draws under the status bar: the `ground` from the medium class up, and in a compact window the `background`
when it has no `AppBar` of its own. Under the shell the status bar's style is the shell's. Two things still set
their own: the shell's own compact `appBar:`, as Material's `AppBar` always did, and a route above the shell,
on the root navigator (a full-screen form pushed over it). A screen in the body cannot change it with an
`AppBar(systemOverlayStyle:)` or an `AnnotatedRegion` of its own (nor could it in 0.1.0): the shell keeps the
body below the status bar. Only an unsized one, `AnnotatedRegion(sized: false)`, reaches it, and only in a
compact window with no nested `Navigator` between it and the shell; do not rely on it. An `AnnotatedRegion`
around the shell (around `MaterialApp`, or in its `builder`) and a `SystemChrome.setSystemUIOverlayStyle` call
now supply only the navigation bar's fields, whose style the
shell leaves to the app. The shell builds its style as Material's `AppBar` builds its default, but does not
read `AppBarTheme.systemOverlayStyle`.

The body keeps its State when the window changes class, a phone turned on its side for one: a field keeps
its text and focus, a list its scroll position. The app passes its page as it is, with no key of its own; a
body the app already put under its own `GlobalKey` keeps working. The app bar and the floating action
button are rebuilt in the other layout, so a stateful widget in them that must outlive the change needs the
app's own `GlobalKey`.

### 3a. Static pages from Dart

A page the app writes outside its Flutter view (the web build's loading page, a static error page,
generated HTML) takes the CSS from the package rather than copying it:

```dart
import 'package:bifrost_ui/static.dart';

final css = '$bifrostCss\n${bifrostAccentCss['heimdall']}';
```

`static.dart` imports nothing from Flutter, so a script the app runs with `dart run` can use it. The
fonts are not in it: serve `css/fonts.css` and its files as
the web section below does, or let the page fall back to the system font.

### 4. Tests

The shared widgets and `BifrostColors.of` also work without the Bifrost theme, so an existing test that
pumps a widget in a bare `MaterialApp` keeps passing; they look right only under `BifrostTheme`.

Goldens, and tests that measure text, need the real fonts; other widget tests do not, and loading the fonts
changes every text's width, which can move what an existing test finds. A `flutter_test_config.dart`
applies to its own directory and the ones under it, so put it in the directory of the goldens (for example
`test/goldens/flutter_test_config.dart`):

```dart
import 'dart:async';

import 'package:bifrost_ui/testing.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadBifrostFonts();
  await testMain();
}
```

Goldens that pin colours or layout change with the redesign: update them, and name them in the pull request.

A glyph Geist lacks is drawn from the bundled JetBrains Mono, the theme's fallback; a glyph neither bundled
font has falls back to the app's own families when it gave the theme some, then to the system's fonts on a
device, and draws as a box in a widget test unless the test loads the app's font.

### 5. CI

Nothing to configure: the pubspec names the public mirror, which Jenkins's checks, the Docker builds and
GitHub-hosted runners (for example a Windows release build) all fetch without a credential.

### 6. The logo and the icons

Copy the files of `logos/<app>/dist` into the app. Run [the renderer](logos.md) first if the app's `dist`
folder does not exist yet. Paths in a Flutter project:

| From `dist/` | To |
|---|---|
| `web/favicon.svg`, `web/favicon.png`, `web/favicon-16.png`, `web/favicon-48.png`, `web/apple-touch-icon.png` | `web/` (the first two replace the template's `favicon.png`; point `index.html` at the rest) |
| `web/icons/*.png` | `web/icons/`, and match the names in `web/manifest.json` |
| `windows/app_icon.ico` | `windows/runner/resources/app_icon.ico` |
| `windows/msix-logo.png` | The file `msix_config: logo_path:` names in `pubspec.yaml` (only an app marked for an MSIX logo has it); the packager derives every tile from it |
| `android/res/*` | `android/app/src/main/res/` (keeps `mipmap-*`, `mipmap-anydpi-v26/ic_launcher.xml` and `values/ic_launcher_background.xml`) |
| `android/res/drawable-*/ic_notification.png` | `android/app/src/main/res/drawable-*/` (only an app marked for a notification icon has them); the app names `drawable/ic_notification` where it builds its notification, and keeps the resource from shrinking if it is only named in code |
| `android/play-store-512.png` | The Play Console listing; it is not part of the build |
| `linux/icon-*.png`, `linux/icon.svg` | Where the app's Linux runner and desktop file load their icon from; Flutter's Linux template has no icon by default, so the app wires it up |
| `flutter/mark.png`, `2.0x/mark.png`, `3.0x/mark.png` | An assets folder, declared under `flutter: assets:`, for the in-app logo (sidebar brand, sign-in); load it as `Image.asset` |

Only the platforms an app ships are rendered (see `logos/logos.json`). No Flutter placeholder icon should
remain.

## Web, with the CSS

Mosaic's web client uses the CSS and fonts instead of the Flutter package.

### 1. The dependency

The repository's root `package.json` (package name `bifrost-tokens`) exposes `css/`. Add it as an npm git
dependency pinned to the same tag:

```json
{
  "dependencies": {
    "bifrost-tokens": "git+https://github.com/artur-rios/bifrost.git#0.3.0"
  }
}
```

The URL is the GitHub mirror, for the same reason as the Flutter dependency's: Forgejo refuses a fetch
without a sign-in.

### 2. The stylesheets

Import three files, in this order. The accent is the app's own; `mosaic` is the example:

```css
@import "bifrost-tokens/fonts.css";
@import "bifrost-tokens/bifrost.css";
@import "bifrost-tokens/accent-mosaic.css";
```

`fonts.css` declares Geist and JetBrains Mono from `woff2` files bundled next to it, so no font request leaves
your own origin (a CSP of `font-src 'self'` is enough). Your bundler must copy the files it references.

### 3. Light and dark

The variables follow the system. To let the user choose, set the `data-theme` attribute on the root element to
`light` or `dark`; remove it to follow the system again:

```js
document.documentElement.dataset.theme = 'dark';
```

### 4. Using the variables

Colours, spacing, radii, motion and type come from `--bf-*` variables, for example:

```css
.card {
  background: var(--bf-surface);
  color: var(--bf-text);
  border: 1px solid var(--bf-border);
  border-radius: var(--bf-radius-card);
  padding: var(--bf-space-16);
}

:focus-visible {
  outline: var(--bf-focus-ring);
  outline-offset: var(--bf-size-focus-offset);
}
```

The names are in [`css/bifrost.css`](../css/bifrost.css) and [`css/accent-mosaic.css`](../css/accent-mosaic.css);
[tokens.md](tokens.md) maps them to the token groups. The same rule applies as in Flutter: do not type a token
value by hand.

### 5. The logo and the icons

Copy the files of `logos/<app>/dist` into the app, as a Flutter app does. Paths in a web project whose desktop
and Android builds go through Tauri:

| From `dist/` | To |
|---|---|
| `tauri/*` | `src-tauri/icons/`, under the names `bundle.icon` lists in `tauri.conf.json` |
| `android/res/*` | `src-tauri/gen/android/app/src/main/res/` |
| `web/*` | The web root (`public/` in a Vite project); point `index.html` and the web manifest at them |

The set has no `icon.icns`: Bifrost renders nothing for macOS. An app with no Tauri build copies `web/*` alone.

## Upgrading

Bump the tag in the pubspec (or `package.json`) and read the changelog first. Before 1.0 a visual or token
change is a minor version, so read every minor you skip. Run the app's tests and update the goldens that the
upgrade is meant to change.

See also: [principles](principles.md), [components](components.md), [logos](logos.md).
