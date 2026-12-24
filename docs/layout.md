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
| Panels | Edge to edge, no gap | Float on the `ground` tone with a gap of `BifrostSizes.panelGap` (8 px) and rounded corners | Same |
| Page title | Display, compact size | Display, medium size | Display, full size |
| Tables (`BifrostAdaptiveCollection`) | One card per item | Table, columns marked `hideInMedium` dropped | Full table |
| Dialogs (`showBifrostDialog`, `showBifrostDialogRoute`) | A form is a full-screen dialog with its actions full width at the bottom; a confirmation is a bottom sheet | Centred dialog, at least 280 px (Material's minimum) and at most `BifrostSizes.dialogMax` (560 px) wide | Centred dialog |
| Toasts (`BifrostToast`) | Above the bottom bar, the window's width less `BifrostSpace.s16` (16 px) each side | At the bottom centre, at most `BifrostSizes.dialogMax` wide | Same |

Details that matter:

- Where the app has an `AppBar`, `BifrostScaffold` keeps it and, from medium up, restyles it as a flat toolbar
  on the content panel with the page title in the display style. The toolbar is 96 px high (a private
  constant of the scaffold, not a token) and grows by the factor `AppBar` draws its title with (the text
  scale, clamped at 1.34), so the title is never clipped. An `AppBar` that sets its own `toolbarHeight` or
  `titleTextStyle` overrides this, and an app bar that is not an `AppBar` is left as it is.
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

## Rules the package does not apply for you

These are tokens and conventions. An app applies them with its own widgets:

- Content width: lists are at most `BifrostSizes.listMax` wide, forms and reading text
  `BifrostSizes.formMax` and `BifrostSizes.readingMax`, centred in the wide class.
- Forms: one column, each field with its label on the outline (where the theme draws it), helper or error
  text below. Two short related fields may share a row from medium up. The primary button is full width in
  compact windows.
- Lists: the same row in every class; secondary columns drop into a second line in compact.

## Density and targets

- Controls are `BifrostSizes.control` (44 px) with a mouse and keyboard and `BifrostSizes.controlTouch` (48 px)
  on touch platforms: Android, iOS and the web. The height follows the platform, not the window: a desktop
  app in a compact window keeps 44 px controls. Rows are `BifrostSizes.row` (60 px).
- `BifrostSizes.navItem` (46 px) is for navigation an app draws itself; the rail and the bar of
  `BifrostScaffold` keep Material's own item sizes.
- Every touch target is at least `BifrostSizes.minTarget` (48 x 48 px) even when the visible control is
  smaller, on desktop too: the theme pads Material's targets on every platform.
- Pass `touchTargets:` to `BifrostTheme.light` or `.dark` to override the platform default.
- A compact density for dense desktop apps (controls of 32 to 36 px) is not part of 0.1.0.

## An app's own breakpoints

An app may keep a boundary its tests already pin when it differs from the table by a pixel or a tier. It may
move one only when no flow changes and its tests are adjusted for the intended layout change.

See also: [components](components.md), [tokens](tokens.md).
