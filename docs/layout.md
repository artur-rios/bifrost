# Layout

How the apps adapt from a 360 px phone to a large desktop. The package does most of it; where it is only a
rule for the app to follow, this page says so.

## Window classes

The class comes from the width of the window. The breakpoints are tokens (`breakpoint` in
[`tokens/tokens.json`](../tokens/tokens.json), `BifrostBreakpoints` in Dart).

| Class | Width | In Dart |
|---|---|---|
| Compact | under 600 | `BifrostWindowClass.compact` |
| Medium | 600 to 1023 | `BifrostWindowClass.medium` |
| Expanded | 1024 to 1439 | `BifrostWindowClass.expanded` |
| Wide | 1440 and up | `BifrostWindowClass.wide` |

```dart
final isPhone = context.bifrostWindowClass == BifrostWindowClass.compact;
final cls = bifrostWindowClassFor(constraints.maxWidth);
```

The shared widgets read the class from the width and accept a `windowClass:` argument to force one, which is
what the gallery and the tests do.

## How each part adapts

| Part | Compact | Medium | Expanded and wide |
|---|---|---|---|
| Navigation (`BifrostScaffold`) | Bottom bar, at most 5 items; more go behind a More item that opens a sheet | Rail, icons with labels, in a floating panel | Wider rail with labels beside the icons, and a `brand` slot |
| Panels | Edge to edge, no gap | Float on the `ground` tone with an 8 px gap and rounded corners | Same |
| Page title | Display, compact size | Display, medium size | Display, full size |
| Tables (`BifrostAdaptiveCollection`) | One card per item | Table, columns marked `hideInMedium` dropped | Full table |
| Dialogs (`showBifrostDialog`) | A form is a full-screen sheet; a confirmation is a bottom sheet | Centred dialog, at most 560 wide | Centred dialog |
| Toasts (`BifrostToast`) | A pill above the bottom bar | A pill at the bottom centre | Same |

Details that matter:

- Where the app has an `AppBar`, `BifrostScaffold` keeps it and, from medium up, restyles it as a flat toolbar
  on the content panel with the page title in the display style. The toolbar is 96 px high and grows with the
  text scale. An `AppBar` that sets its own `toolbarHeight` or `titleTextStyle` overrides this.
- The sidebar's width is `BifrostSizes.sidebar` (272).
- In compact windows, `BifrostPageHeader` puts the actions below the title; from medium up they sit at its
  right, taking at most half the width and wrapping when they need more.
- `BifrostAdaptiveCollection` does not scroll itself. Put it in a scrolling page.
- A desktop-only app adapts down to its own minimum window, not to 360 px.

## Rules the package does not apply for you

These are tokens and conventions. An app applies them with its own widgets:

- Content width: lists are at most `BifrostSizes.listMax` wide, forms and reading text
  `BifrostSizes.formMax` and `BifrostSizes.readingMax`, centred in the wide class.
- Forms: one column, label above the field, helper or error text below. Two short related fields may share
  a row from medium up. The primary button is full width in compact windows.
- Lists: the same row in every class; secondary columns drop into a second line in compact.

## Density and targets

- Controls are `BifrostSizes.control` (44 px) with a mouse and keyboard and `BifrostSizes.controlTouch` (48 px)
  on Android, iOS and the web. Rows are 60 px and navigation items 46 px.
- Every touch target is at least `BifrostSizes.minTarget` (48 x 48) even when the visible control is smaller.
- Pass `touchTargets:` to `BifrostTheme.light` or `.dark` to override the platform default.
- A compact density for dense desktop apps (controls of 32 to 36 px) is not part of 0.1.0.

## An app's own breakpoints

An app may keep a boundary its tests already pin when it differs from the table by a pixel or a tier. It may
move one only when no flow changes and its tests are adjusted for the intended layout change.

See also: [components](components.md), [tokens](tokens.md).
