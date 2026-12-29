# Changelog

All notable changes to Bifrost are recorded in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Maestro's rendered icon set, `logos/maestro/dist/`: the Linux icons, the Windows `.ico` and MSIX logo
  (`windows/msix-logo.png`, 1240 px), the in-app mark for Flutter (`flutter/mark.png` at 1x, 2x and 3x) and
  the contact sheet. Sizes of 24 px and under draw its new small symbol, `logos/maestro/symbol-small.svg`
  (the M at a heavier stroke with the accent dot at its centre).
- The icon renderer writes the files a Tauri app's bundle names, for an app that lists the `tauri` platform in
  `logos/logos.json`: `tauri/32x32.png`, `128x128.png`, `128x128@2x.png` (256 px), `icon.png` (512 px) and
  `icon.ico`. Such an app lists it in place of `linux` and `windows`; `docs/adopting.md` says where a web app
  copies them.
- Mosaic's rendered icon set, `logos/mosaic/dist/`: the web, Android and Tauri icons, the in-app mark
  (`flutter/mark.png` at 1x, 2x and 3x) and the contact sheet.

## [0.3.0] - 2026-12-28

### Added

- `fontFamilyFallback` on `BifrostTheme.light` and `.dark`, an app's own font families (an emoji font it
  bundles for the web, where a glyph no font has is fetched from a CDN): every text style of the theme, its
  text themes, component themes and the collapsed rail's labels included, falls back to them after the
  bundled JetBrains Mono, exactly as given. Equal lists return the same theme. Empty, the default, draws as
  before. `BifrostTextStyles.mono` and `.bodyStrong` take the app's families with `copyWith`, after their own
  (see `docs/adopting.md`).
- `BifrostScaffold`'s `footer`, a bar the shell keeps under the page at every window size (a music player's
  playback bar): in a compact window across the window above the bottom bar, with the bar's top line above
  it too; from medium up a floating panel of its own under the rail and the content. Its State is kept when
  the window changes class, snack bars float above it, and it paints no background of its own. Null, the
  default, draws the shell as before. The gallery captures its Shell page with one.
- `BifrostScaffold.withNavigation`, the shell for an app whose navigation is a widget of its own (a list that
  grows, groups with a divider, entries with badges or menus of their own), which a list of destinations
  cannot carry. It takes the widget and its `navigationWidth`, and draws the floating layout at every window
  class: the navigation in a panel of that width under the `brand` (where the sidebar's sits, staying while
  the navigation scrolls), the page's panel with its `appBar` and `body`, the `footer` across both, toasts
  above it, the ground's status-bar style and the window class scope. No rail and no bottom bar: it is for a
  window that is never compact. The default constructor is unchanged; two new fields, `navigation` and
  `navigationWidth`, are null there. The gallery's Shell page has a case (`shell_own_navigation` goldens).
- The theme covers sliders: Material's classic round thumb and the filled part in the accent on a 4 px track
  with round ends (`BifrostSizes.sliderTrack`, `--bf-size-slider-track`), the unfilled part in `fieldBorder`,
  the focus overlay around a focused thumb, a 48 px target, a `muted` thumb when disabled, the value as a
  tooltip, and a secondary value (a buffered range) in the tone halfway between the unfilled part and the
  fill. A `Slider` needs no `SliderTheme` of its own. The gallery's Inputs page ends with sliders, captured in
  their own goldens. An app's existing `Slider`s take this look on upgrading; a local `SliderTheme` still wins
  over it, so an app drops its own to take the shared look.
- `barrierDismissible` on `showBifrostDialog` and `showBifrostDialogRoute`, true by default: false keeps a
  tap outside a centred dialog, a tap on the barrier or a drag down of a compact confirmation's sheet, and
  the Escape key in all three forms (the full-screen form included, which has no barrier to tap) from
  closing it. The sheet then shows no drag handle and keeps its title `BifrostSpace.s24` from its rounded top
  edge. With the default, a barrier tap and Escape already ask a `PopScope`; whether a `PopScope` holds the
  sheet's drag depends on the Material library (material_ui 1.13.0 and later ask it, 1.11.x pops the sheet
  outright), so a form that must not be dragged away passes `barrierDismissible: false`. The gallery's
  Feedback page has a held confirmation (`confirmation_sheet_held` goldens).
- `BifrostDialogLayout`'s `notice`, a part pinned between the scrolling content and the actions in all three
  forms, for a line that must be seen without scrolling (a refusal, a progress line): above the action row in
  the centred dialog, at the content's keyline, wrapping within the width the other parts set, and read after
  the content and before the actions as a live region, which a screen reader reads out when it appears or
  changes. It takes at most a third of the room the dialog's body has (above the keyboard), and less when the
  content would keep under two touch targets, and scrolls within that when taller. Null draws as before. The
  gallery's Feedback page has a form with one, and the gallery shows both held dialogs when run.
- `BifrostDialogLayout`'s `canClose`, true by default: false disables the full-screen form's close button
  (announced as disabled), for a form that must not close while it works. The route does not tell its
  widgets when a `PopScope`'s `canPop` changes, so the app says it here, with its `PopScope(canPop: !busy)`.
  `canClose: false` alone leaves the system's back able to close the form.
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
- Chimera's rendered icon set, `logos/chimera/dist/`: the web favicons and icons, the Linux icons, the
  Windows `.ico`, the in-app mark for Flutter (`flutter/mark.png` at 1x, 2x and 3x) and the contact
  sheet. Sizes of 24 px and under draw its new small symbol, `logos/chimera/symbol-small.svg`.
- Android's notification icon in the renderer: an app marked `"notification": true` in
  `logos/logos.json` gets `android/res/drawable-<density>/ic_notification.png` at 24 to 96 px, the small
  symbol all white inside the 2 dp margin, shown on a light and a dark strip of its contact sheet.
- The MSIX logo in the renderer: an app marked `"msix": true` in `logos/logos.json` gets
  `windows/msix-logo.png`, the `.ico`'s rounded tile at 1240 px, the master the MSIX packager derives
  every tile from.

### Changed

- The styles of the theme and of `BifrostTextStyles` name Bifrost's families in full
  (`packages/bifrost_ui/Geist`) and carry no `package`; the fonts drawn are the same. A family an app gives
  one of them with `copyWith(fontFamily:)` is now used as given (before, it was prefixed with Bifrost's
  package), and such a style is no longer `==` to a hand-built `TextStyle` with `package: 'bifrost_ui'`.
- The shell draws a copy of the app's `AppBar` in every window class (before, only from medium up), its
  metrics (toolbar height, title style, spacing, leading width, padding after the actions) as the copy's own
  arguments where the app set none. A test that finds the bar by identity (`find.byWidget(bar)`) no longer
  matches it in a compact window either; one by key or type does. An `AppBar` subclass passed to the shell is
  copied as a plain `AppBar` in every window class now, as it was from medium up. A widget inside the bar that
  reads `AppBarTheme.of(context)` now sees the app's theme, not the bar's metrics.
- A compact confirmation's actions stay at the bottom of its sheet when its content is taller than the
  window, as the full-screen form's do; the title and the content scroll above them. In 0.2.0 they scrolled
  with the content.
- In a compact window, and in a short one, a page bar's `Text` title too wide for one line (the shell's own
  `appBar:` and `bifrostPageBar` alike) wraps onto a second line before it is cut, and ends in an ellipsis
  after the second, as the full-screen form's title does. In 0.2.0 it was cut on one line ("Test .NET
  Projects with Covera…" at 360 px). The bar keeps its 56 px, which two lines fill at the normal text size,
  so a title that fits one line draws as before; at a larger text size a title on two lines grows the bar to
  hold them, the leading widget and the actions centred on it. A title that is another widget, a `Text` with
  its own font size, a style that does not inherit, or its own `maxLines`, `overflow` or `softWrap`, and an
  `AppBar` with its own `toolbarHeight` or `titleTextStyle` are drawn as before. From medium up nothing
  changes. The gallery's Shell page has a case (`shell_long_title` goldens).

### Fixed

- The full-screen form's bar measures its title as the title is drawn: with bold text, the platform's
  text-spacing overrides (letter, word and line spacing) and the locale. Before, it measured the plain title,
  so with those settings a title that wrapped onto two lines at a larger text size could be taller than the
  bar, which did not grow enough to hold it.
- A glyph Geist lacks (✓, ⋮, ✕) is drawn from the bundled JetBrains Mono: every style of the theme, the text
  theme's, Material's own text themes and `BifrostTextStyles`, names it as its `fontFamilyFallback`. Before,
  the platform's fonts drew it on a device, and on the web Flutter fetched a fallback font from a CDN.
- A notice coming or going (a refusal after Save, a progress line) keeps the dialog's content and actions:
  each form has one tree shape with a notice or without, so typed text, the focus and the scroll offset
  stay.
- The full-screen form's close button asks the route, as the system's back does (`Navigator.maybePop`): a
  `PopScope` above the layout can keep the form open, and its `onPopInvokedWithResult` runs, so an app that
  pops with its own result there gets it from the close button too. Before, the button popped the route
  whatever the scope said, with null. This changes behaviour for an app that has one: any `PopScope`,
  `Form(canPop:)` or `WillPopScope` in the route now governs a tap on the close button, as it does the back.
- A dialog, a menu or a sheet opened from an action of the page bar (`bifrostPageBar`, and so the shell's
  `appBar:`) no longer takes the bar's own metrics: the bar set its toolbar height, title style, spacing and
  leading width through a `Theme` around the `AppBar`, which a route captures from the action that opens it,
  so a full-screen form opened from a bar's gear drew its close button 4 px further in and its title at
  another place and size. The metrics are now the `AppBar` copy's own arguments (see Changed). Bifrost's
  dialogs are also opened from just outside the bar, past
  the icon and text themes Material's `AppBar` puts around its actions, so their close button is drawn in the
  same colour as from anywhere else.
- A footer that is there but takes no height (a playback bar with nothing loaded, kept mounted) no longer
  leaves a gap under it: from medium up the gap under the footer's panel is the footer's own height up to
  `BifrostSizes.panelGap`, so the panels end one gap from the window's bottom instead of two. A footer of 8 px
  or more is drawn as before; Orpheus' footer, whose playback bar is always 72 px, does not move.
- A button whose label wraps (a long label in a narrow column, or a large text size) and a segmented button
  with `direction: Axis.vertical` keep the corners of a one-line control, half its height (24 px with touch
  targets, 22 px without), instead of turning into an oval with the dividers cut across its curved ends. The
  focus ring follows the corners 2 px out, and the selected first or last segment's tint is clipped to them. A
  control one line high is drawn exactly as before: the 0.2.0 goldens are unchanged. Chips, the floating
  action button and the status pill, whose labels never wrap, stay stadiums. The gallery's Actions page ends
  with such controls, captured in their own goldens (`tall_controls`).
- A button whose label wraps or is set large keeps room above and below it: the theme's buttons (filled,
  tonal, elevated, outlined, text, and their icon-and-label forms) are padded `BifrostSpace.s8` above and below
  the label, where they were padded at the sides only and a wrapped label touched the edges. One line and the
  room (22 + 16 px) stay under the control's height, so a one-line button at the default text size is as
  before. From a text scale of about 1.45 with touch targets (48 px), 1.27 without (44 px), one line and the
  room exceed it, and a one-line button is taller than before: 60 px at twice the text size, where it was 48
  or 44. An app whose tests measure buttons at a large text size will see it. The segmented button keeps
  Material's own padding of its segments.

## [0.2.0] - 2026-12-25

### Added

- `BifrostLinkButton`, an inline action whose label starts at the leading edge of its own box, for a
  keyline where a `TextButton`'s padding would put the label 22 px in: a `TextButton` with no horizontal
  padding, underlined on hover and press, with the theme's focus ring and a tap target of at least 48 by 48
  on touch. The gallery's Actions page shows it.
- `bifrostPageBar(context, appBar)`, the shell's page bar for an app whose screens each build their own
  `Scaffold(appBar: …)` inside `BifrostScaffold`'s `body`: the same lining up on the page inset, display title
  and taller toolbar from medium up, and standard form in compact and short windows as the shell's own
  `appBar:`, which goes through the same function. The gallery draws its Shell page that way too, and that
  drawing is checked against the Shell page's goldens.
- Moneta's rendered icon set, `logos/moneta/dist/`: the web favicons and icons, the in-app mark for
  Flutter (`flutter/mark.png` at 1x, 2x and 3x) and the contact sheet.
- `BifrostScaffold`'s `selectedIndex` may be null, for a screen under no destination (a form opened from
  one): the rail and the sidebar highlight nothing, and the compact bar with a More item shows More selected,
  its sheet marking no tile. The compact bar without a More item draws every destination unselected, but
  Material's `NavigationBar` must select one: it is given the first, which a screen reader still announces
  as selected. A call with an `int` compiles and draws as before.
- `useRootNavigator` on `showBifrostDialog` and `showBifrostDialogRoute`, `showDialog`'s own parameter of
  that name: true by default, false to open the dialog, the full-screen form or the bottom sheet on the
  navigator nearest `context`.

### Fixed

- The compact confirmation's bottom sheet opens on the root navigator, as the dialog and the full-screen
  form always did. In 0.1.0 it opened on the nearest navigator: inside a shell with a navigator of its own
  (go_router's `ShellRoute`) it sat in the shell's panel and the shell's bottom bar stayed tappable under
  it. An action that closes the sheet must pop with its own `BuildContext`, as the examples do: a context
  kept from the screen under the shell (or go_router's `context.pop()` on it) now pops the shell's page, and
  the sheet no longer sees what is provided only below the shell, as the dialog never did. Pass
  `useRootNavigator: false` for the old placement.
- The compact confirmation's bottom sheet keeps clear of the status bar: in 0.1.0 a sheet taller than the
  window took its whole height and its handle and title went under the status bar. Beside a cutout at the
  window's side the sheet itself is now inset, where its content alone was.
- A full-screen form's title wraps onto a second line before it is cut, and ends in an ellipsis after the
  second; in 0.1.0 it was cut on one line ("New recurring commitment" at 360 px). The bar keeps its 56 px,
  which two lines fill at the normal text size, so a one-line title draws as before; at a larger text size a
  title on two lines grows the bar to hold them.
- A centred dialog's actions that do not fit one row stack full width, one under another in their order,
  `BifrostSpace.s8` apart, the primary (the last) lowest, as the compact sheet stacks them; in 0.1.0 Material
  stacked them each at its own width against the end, a ragged column (Cerberus' sign-out actions, whose
  labels are long, at 768 and 1440 px). They fit by Material's own measure, their widths and not their
  count, so actions that fit stay in their row exactly as before. `AlertDialog.actions` now holds one widget
  that lays the app's actions out; a test that finds an action by key, type or text still finds it.
- A page bar's display title that does not fit on one line steps down instead of being cut: from the
  expanded class up from 52 px to 40, then, as in the medium class, to the standard bar's headline (21);
  only a title too long even for the headline ends in an ellipsis. In 0.1.0 it was cut at the display size
  ("Two-factor authentication" with a back button in a 1024 px window), where an app's own standard bar
  never cut it. It is measured in the room the bar really leaves it, its leading widget and actions taken
  out, at the bar's clamped text scale. The toolbar keeps its height, a title that fits draws as before, and
  a resize across a step keeps the bar's and the page's state. The measure is the one `Text` draws with,
  the accessibility text-spacing overrides of a web build included. Only a `Text` title steps (a
  `Text.rich` too, unless it holds a `WidgetSpan`); another title widget, a `Text` whose own style sets a
  font size or does not inherit, and an `AppBar` with its own `titleTextStyle` are drawn as given. Applies
  to the shell's own `appBar:` and to `bifrostPageBar`. From the medium class up the `AppBar` in the tree
  is therefore a copy of the app's, with the same key and arguments: a test that finds the bar by identity
  (`find.byWidget(bar)`) no longer matches it, one by type or key does. A `Text` title is remounted when the
  window crosses between the standard form (compact or short) and the display form, which a stateless
  `Text` does not show; any other title widget (a search field) is never wrapped, so never remounted.
- Turning a phone on its side, or any resize between the compact layout and the one from the medium window
  class up (600 px wide when the scaffold reads the width), no longer resets the page inside
  `BifrostScaffold`: a text field keeps its text and focus and a list its scroll position. Apps no longer
  need their own `GlobalKey` on the body; one that has it keeps working.
- Changing `BifrostPanel`'s `floating` keeps the same surface around what the panel holds: nothing under it
  is moved or rebuilt. The corners now animate between rounded and square, over the 200 ms Material
  animates a shape in; in 0.1.0 the switch was instant.
- `BifrostScaffold` sets the status bar's style for the surface it draws under the status bar: from the
  medium class up the `ground` (in 0.1.0 nothing set it there, the app bar being inside the panel), and in a
  compact window the `background` when the shell has no `AppBar` of its own, so a screen whose bar is its own
  gets dark icons on the light theme and light icons on the dark one. The style is built as Material's
  `AppBar` builds its default; `AppBarTheme.systemOverlayStyle` is not read. Under the shell the status bar's
  style is now the shell's: the shell's own compact `AppBar` sets it as in 0.1.0, and a route above the shell
  (on the root navigator) sets its own, but a screen in the body cannot reliably change it (nor could it in 0.1.0),
  and an `AnnotatedRegion` around the shell or a `SystemChrome.setSystemUIOverlayStyle` call, which set it in
  0.1.0 from the medium class up and in a compact window without a shell `AppBar`, now supplies only the
  navigation bar's fields. The navigation bar's style is left alone.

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

[Unreleased]: https://git.techcraftsmen.net/artur-rios/bifrost/compare/0.3.0...HEAD
[0.3.0]: https://git.techcraftsmen.net/artur-rios/bifrost/compare/0.2.0...0.3.0
[0.2.0]: https://git.techcraftsmen.net/artur-rios/bifrost/compare/0.1.0...0.2.0
[0.1.0]: https://git.techcraftsmen.net/artur-rios/bifrost/src/tag/0.1.0
