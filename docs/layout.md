# Layout

How the apps adapt from a 360 px phone to a large desktop. The package does most of it; where it is only a
rule for the app to follow, this page says so.

The numbers quoted on this page are the values in `tokens/tokens.json` at the time of writing, each beside the
name of its token; the file is the source, and the page is updated when it changes.

## Window classes

The class comes from the width of the window. The breakpoints are tokens (`breakpoint` in
[`tokens/tokens.json`](../tokens/tokens.json), `BifrostBreakpoints` in Dart).

| Class | Width | In Dart |
|---|---|---|
| Compact | under 600 (`BifrostBreakpoints.medium`) | `BifrostWindowClass.compact` |
| Medium | 600 up to 1024 (`BifrostBreakpoints.expanded`) | `BifrostWindowClass.medium` |
| Expanded | 1024 up to 1440 (`BifrostBreakpoints.wide`) | `BifrostWindowClass.expanded` |
| Wide | 1440 (`BifrostBreakpoints.wide`) and up | `BifrostWindowClass.wide` |

```dart
final isPhone = context.bifrostWindowClass == BifrostWindowClass.compact;
final cls = bifrostWindowClassFor(constraints.maxWidth);
```

`context.bifrostWindowClass` returns the class of the nearest `BifrostWindowClassScope`, and the class of the
window's width when there is none. `BifrostScaffold` places a scope around its content with the class it
resolved: the one passed as its `windowClass:` argument, else the width's. So an app that keeps its own
boundaries passes its class to the scaffold once, and the page header, the adaptive collection, the dialogs
and the app's own widgets under it all follow. An app without the scaffold places a
`BifrostWindowClassScope` itself. `BifrostAdaptiveCollection` still takes a `windowClass:` of its own,
which wins over the scope. A dialog's route is built outside the shell, so `showBifrostDialog` and
`showBifrostDialogRoute` read the class where they are called and carry it into the dialog.

## How each part adapts

| Part | Compact | Medium | Expanded and wide |
|---|---|---|---|
| Navigation (`BifrostScaffold`) | Bottom bar, at most 5 items; more go behind a More item that opens a sheet | Rail, icons with labels under them, in a floating panel | Wider rail with labels beside the icons, and a `brand` slot |
| An app's own navigation (`BifrostScaffold.withNavigation`) | The same floating panel as from medium up: the shell does not fold it into a bar, and the constructor is for windows that are never compact | A floating panel `navigationWidth` wide, the `brand` at its head where the sidebar's sits | Same |
| Footer (`BifrostScaffold.footer`) | Across the window above the bottom bar, a line above it and another above the bar; without a bar it keeps clear of the bottom inset itself | A floating panel under the navigation and the content, as wide as both, `BifrostSizes.panelGap` from them and from the window's edges; a footer that takes no height takes no gap either (the gap under it is its height, up to `panelGap`) | Same |
| Panels | Edge to edge, no gap | Float on the `ground` tone with a gap of `BifrostSizes.panelGap` (8 px) and rounded corners | Same |
| Page title (the app bar's title) | Headline (21/28), in the standard toolbar, on a second line when it does not fit one | Display, medium size, in the display toolbar | Display, full size, in the display toolbar |
| Page inset (`bifrostPageInset`) | `BifrostSizes.pageInsetCompact` (16 px) | `BifrostSizes.pageInsetMedium` (24 px) | `BifrostSizes.pageInsetExpanded` (40 px) |
| Tables (`BifrostAdaptiveCollection`) | One card per item | Table, columns marked `hideInMedium` dropped | Full table |
| Dialogs (`showBifrostDialog`, `showBifrostDialogRoute`) | A form is a full-screen dialog with its actions full width at the bottom; a confirmation is a bottom sheet | Centred dialog, at least 280 px (Material's minimum) and at most `BifrostSizes.dialogMax` (560 px) wide | Centred dialog |
| Toasts (`BifrostToast`) | Above the bottom bar, and above the footer when there is one, the window's width less `BifrostSpace.s16` (16 px) each side | At the bottom centre, above the footer when there is one, at most `BifrostSizes.dialogMax` wide | Same |

Details that matter:

- Where the app has an `AppBar`, `BifrostScaffold` keeps it. In a compact window it is the standard toolbar
  with the title in the headline style (21 on 28); the compact display size stays in the tokens for in-page
  titles, such as an auth screen's. From medium up the shell restyles it as a flat toolbar on the content
  panel with the page title in the display style. The toolbar is 96 px high (a private constant of the
  scaffold, not a token) and grows by the factor `AppBar` draws its title with (the text scale, clamped at
  1.34), so the title is never clipped. An `AppBar` that sets its own `toolbarHeight` or `titleTextStyle`
  overrides this, and an app bar that is not an `AppBar` is left as it is. In every form the toolbar lines
  up with the page inset (see [The page inset](#the-page-inset)).
- A display title too wide for one line steps down instead of being cut. It is measured, at the clamped
  text scale, in the room the bar gives it (the toolbar less its leading widget, its actions and the
  spacing around the title): in the expanded and wide classes it goes from the full display size (52) to
  the medium one (40), then, as in the medium class, to the standard bar's title style (the theme's
  `appBarTheme.titleTextStyle`, the headline, 21 on 28), each on one line. Only at the headline is a title
  that still does not fit cut with an ellipsis, as the standard bar's title is. The toolbar keeps its
  height and a smaller title is centred where the large one was; a title that fits draws as before. Only a
  `Text` title steps (a `Text.rich` too, unless it holds a `WidgetSpan`); any other title widget, a `Text`
  whose own style sets a font size or does not inherit, and an `AppBar` with its own `titleTextStyle` are
  drawn as given and are the app's to fit. The title is measured as `Text` draws it, with the
  accessibility text-spacing overrides (a web build's) and a `Text`'s own text scaler. The compact and
  short forms keep the headline and are not stepped.
- In a short window the display toolbar would leave the body too little room. When the visible height (the
  window's height less the keyboard's inset) is under `BifrostSizes.shortWindow` (480 px), as on a phone on
  its side or a tablet with the keyboard up, the shell keeps its ground, panels and rail but draws the app
  bar in its standard form, the toolbar height and title style of a compact window. It switches back when
  the keyboard closes.
- With a single destination there is nothing to navigate: a compact window shows the body alone, without a
  bar, and from medium up the ground, the content panel and the toolbar stay and only the rail is left out.
- The body sits inside a `SafeArea` in every layout; in a compact window the bottom inset belongs to the bar.
  A body that has its own `SafeArea` does not get the padding twice.
- Navigation labels use the `navLabel` type style (`BifrostTypeScale.navLabel`, 12 on a 16 px line). The
  bottom bar keeps each label on one line and ends it in an ellipsis. The collapsed rail gives a label up to
  two centred lines in the rail's width, clamps its text scale at 1.3 as Material's bar does, and shows the
  full label as a tooltip. The extended rail's labels are one line in the strong body style (`bodyStrong`).
- The `brand` starts at the same inset as the rail's icons.
- The sidebar's width is `BifrostSizes.sidebar` (272 px).
- In compact windows, `BifrostPageHeader` puts the actions below the title; from medium up they sit at its
  right, taking at most half the width and wrapping when they need more.
- `BifrostAdaptiveCollection` does not scroll itself. Put it in a scrolling page.
- A desktop-only app adapts down to its own minimum window, not to 360 px.

## The page inset

The horizontal padding of a page's content: `BifrostSizes.pageInsetCompact` (16 px),
`BifrostSizes.pageInsetMedium` (24 px) and `BifrostSizes.pageInsetExpanded` (40 px, the wide class too).
Read it in one call, `context.bifrostPageInset` (it follows the `BifrostWindowClassScope`) or
`bifrostPageInset(windowClass)`; in CSS, `--bf-size-page-inset-compact`, `-medium` and `-expanded`.

`BifrostScaffold` lines the app's `AppBar` up with it by one rule, in every form (the standard toolbar of a
compact or short window and the display toolbar):

- The toolbar's own metrics are a 48 px leading box (one tap target), a title spacing of 12 and no padding
  after the actions. In that row a 24 px icon's glyph starts 12 px in, a title without a leading widget
  starts 12 px in, and the last action's glyph ends 12 px before the end.
- The shell moves the whole row in by the page inset less 12, on both sides. It does so through the
  horizontal padding of the `MediaQuery` that the app bar's own `SafeArea` reads, added to the device's
  padding (a phone's notch on its side is kept, and the inset is added to it).

Measured from the edge of the surface the bar sits on (the window in a compact window, the content panel
from medium up):

- Without a leading widget the title starts at the inset.
- With one, whichever it is (an `IconButton`, a `BackButton`, `CloseButton` or `DrawerButton`, the back
  button `AppBar` implies on a pushed route, or an icon button wrapped in a `Builder` or `Tooltip`), its
  24 px glyph starts at the inset, its button is at most 48 px wide, and the title starts 24 px after the
  glyph.
- The last action's glyph ends at the inset from the other edge, and every icon button keeps its full 48
  px target inside the surface. A long title ends 24 px before the first action's glyph, or at the inset
  without actions: from medium up it first steps down to a smaller size (see
  [How each part adapts](#how-each-part-adapts)), and only a title too long for the headline is cut there
  with an ellipsis; in a compact or short window it wraps onto a second line, and only a title too long for
  two lines ends in an ellipsis.
- Right to left, the same holds mirrored. The text scale does not move any of it.

Consequences of the rule:

- The bar's background still spans the surface. A `bottom` (a `TabBar`) is moved in with the row, so its
  tabs line up with the content.
- An app bar with `primary: false` reads no safe-area padding: it is left in Material's place.
- An `AppBar` that sets its own `titleSpacing`, `leadingWidth` or `actionsPadding` keeps its value, which
  then applies inside the moved row. One that sets its own `toolbarHeight` keeps it, and the scaffold
  reserves exactly that height. An app bar that is not an `AppBar` is left as it is.

Pad the page's own content by the same inset, so that it starts under the toolbar's title or leading icon.

## Rules the package does not apply for you

These are tokens and conventions. An app applies them with its own widgets:

- Content width: the content column is capped, at `BifrostSizes.listMax` for lists and at
  `BifrostSizes.readingMax` for reading pages and the column a form sits in; a form's fields are at most
  `BifrostSizes.formMax`. The column starts at the page inset and is aligned to the start edge, under the
  page title, in every window class: it is not centred. Dialogs, toasts, the empty, loading and error states
  and auth-style cards stay centred.
- Forms: one column, each field with its label on the outline (where the theme draws it), helper or error
  text below. Two short related fields may share a row from medium up. The primary button is full width in
  compact windows.
- Lists: the same row in every class; secondary columns drop into a second line in compact.

## Density and targets

- Controls are `BifrostSizes.control` (44 px) with a mouse and keyboard and `BifrostSizes.controlTouch` (48 px)
  on touch platforms: Android, iOS and the web. The height follows the platform, not the window: a desktop
  app in a compact window keeps 44 px controls. Rows are `BifrostSizes.row` (60 px).
- `BifrostSizes.navItem` (46 px) is for navigation an app draws itself (the entries of
  `BifrostScaffold.withNavigation`'s widget), inside a 48 px target; the rail and the bar of
  `BifrostScaffold` keep Material's own item sizes.
- Every touch target is at least `BifrostSizes.minTarget` (48 x 48 px) even when the visible control is
  smaller, on desktop too: the theme pads Material's targets on every platform.
- Pass `touchTargets:` to `BifrostTheme.light` or `.dark` to override the platform default.
- A compact density for dense desktop apps (controls of 32 to 36 px) is not part of 0.1.0.

## An app's own breakpoints

An app may keep a boundary its tests already pin when it differs from the table by a pixel or a tier. It may
move one only when no flow changes and its tests are adjusted for the intended layout change.

See also: [components](components.md), [tokens](tokens.md).
