# Components

Bifrost works theme-first. `BifrostTheme` builds a `ThemeData` that themes the Material components an app
already uses, so the app's widgets stay in the tree and its keys, finders and tests keep working. On top of
that the package adds a few shared widgets, only where Material has nothing.

Everything is imported from one library, and the package imports `package:material_ui/material_ui.dart`,
never `package:flutter/material.dart`:

```dart
import 'package:bifrost_ui/bifrost_ui.dart';
```

To see every component in both themes at three widths, look at the gallery's golden images in
[`gallery/test/goldens/`](../gallery/test/goldens): one page each for
[actions](../gallery/test/goldens/actions_light_768.png),
[inputs](../gallery/test/goldens/inputs_light_768.png),
[data](../gallery/test/goldens/data_light_768.png),
[feedback](../gallery/test/goldens/feedback_light_768.png) and
[shell](../gallery/test/goldens/shell_light_768.png), plus the
[foundations](../gallery/test/goldens/foundations_light_768.png). File names are
`<page>_<light|dark>_<360|768|1440>.png`.

## What the theme covers

`BifrostTheme.light(accent: ...)` and `BifrostTheme.dark(accent: ...)` theme these, all in both themes:

- Actions: filled, outlined and text buttons (pills), icon buttons, the floating action button.
- Inputs: text fields and selects, checkbox, radio, switch, segmented buttons, chips, the search bar.
- Surfaces: cards, dialogs, bottom sheets, menus, popup menus, tooltips, snack bars.
- Navigation: app bar, navigation bar, navigation rail, drawer, tabs.
- Data: list tiles, data tables, progress indicators, dividers, badges, scrollbars.

The text theme is the type scale of the token file, in Geist. The colours are in `BifrostColors`.

Things an adopter should know, because they differ from stock Material:

- A text field's label stays on the outline.
- In dark mode dialogs, bottom sheets and menus use the `surface` tone, one step above `background`.
- The headline is one size, 21/28 (`BifrostTypeScale.headline`), in every window class. The display style has three sizes (compact,
  medium, expanded), and `BifrostPageHeader` and `BifrostScaffold` pick the right one.
- A focused filled button draws its 2 px outline in the text colour, because an accent outline on an accent
  fill would be invisible. Outlined and text buttons, chips, segmented buttons and fields use the accent. The
  floating action button keeps Material's focus overlay, because Material does not let a theme draw an
  outline on it.
- A selected list tile reads in the text colour, title and subtitle alike, on the `raised` tone.
- `bodyLarge`, the text style inside a text field, has a 24 px line (the body token says 22) so that a text
  field and Material's dropdown draw the same 44 or 48 px outline. `bodyMedium` is the body token.
- Navigation-bar labels stay on one line and end in an ellipsis instead of wrapping mid-word.
- The extended navigation rail shows Material's selection indicator around the icon, not a pill across the
  whole row.
- Disabled outlined buttons, checkboxes, radios and switches look disabled.
- Reduced motion: when the platform asks for it, page transitions return the page untouched.

### Touch targets

`BifrostTheme.light` and `.dark` size controls to `BifrostSizes.control` (44 px), or `controlTouch` (48 px) on Android, iOS and the web. To force one,
pass `touchTargets: true` or `false`:

```dart
BifrostTheme.light(accent: BifrostAccents.heimdall, touchTargets: true)
```

## Shared widgets

Each wraps or composes the Material widget an app already uses: `BifrostScaffold` builds a `NavigationBar` or
a `NavigationRail`, `BifrostAdaptiveCollection` builds a `DataTable` or `Card`s, `BifrostToast` shows a
`SnackBar`, `showBifrostDialog` shows an `AlertDialog`, and the theme-mode control is a `SegmentedButton`.
None replaces its Material widget with a look-alike.

The examples below are fragments: `context` is the one of a widget under a `MaterialApp` that uses a Bifrost
theme.

### BifrostScaffold

The shell of an app. From one list of destinations it builds a bottom bar in compact windows, a rail in a
floating panel from medium up, and a wider rail with labels (and your `brand`) in expanded and wide windows.
Each destination takes the `key` your tests already use.

```dart
BifrostScaffold(
  destinations: const [
    BifrostDestination(icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
    BifrostDestination(icon: Icons.settings_outlined, label: 'Settings'),
  ],
  selectedIndex: index,
  onDestinationSelected: (i) => setState(() => index = i),
  appBar: AppBar(title: const Text('Home')),
  body: const HomePage(),
)
```

With more than `maxBarItems` (5) destinations, the compact bar shows the first four and a More item that opens
a sheet with the rest (`moreLabel` and `moreIcon` change it). With fewer than two destinations it is a plain
`Scaffold`, since one destination is not navigation. `selectedIndex` must be inside the list.

### BifrostPageHeader

The title of a page, in the display style, with an optional subtitle and actions. From medium up the actions
sit at the right; in compact windows they sit below.

```dart
BifrostPageHeader(
  title: 'Users',
  subtitle: 'Everyone with access',
  actions: [FilledButton(onPressed: invite, child: const Text('Invite'))],
)
```

### BifrostPanel

A `background`-coloured surface. With `floating: true` (the default) it has rounded corners; `BifrostScaffold`
uses it for the rail and the content. Use it when you build your own floating layout.

### BifrostEmptyState, BifrostLoadingState, BifrostErrorState

The three states of a page that has no content yet. All three are centred.

```dart
const BifrostLoadingState(label: 'Loading users')

BifrostEmptyState(
  icon: Icons.group_outlined,
  title: 'No users yet',
  message: 'Invite the first one.',
  action: FilledButton(onPressed: invite, child: const Text('Invite')),
)

BifrostErrorState(
  title: 'Could not load users',
  message: 'Check your connection.',
  onRetry: reload,
  retryLabel: 'Try again',
)
```

### BifrostAdaptiveCollection

A table from medium up and one card per item in compact windows. A column can be dropped from the table of a
medium window with `hideInMedium`. It does not scroll vertically: it takes the height of its rows and expects
the page to scroll, so it can sit under a page header. A table wider than its room scrolls sideways by itself.
For a long list, paginate; it does not build rows lazily.

```dart
BifrostAdaptiveCollection<User>(
  items: users,
  columns: [
    BifrostColumn(label: 'Name', cell: (context, u) => Text(u.name)),
    BifrostColumn(label: 'Email', cell: (context, u) => Text(u.email), hideInMedium: true),
  ],
  cardBuilder: (context, u) => Text(u.name),
  onTap: openUser,
)
```

### showBifrostDialog

A centred dialog from medium up. In compact windows a `BifrostDialogSize.form` (the default) is a full-screen
sheet with a close button, and a `BifrostDialogSize.confirmation` is a bottom sheet. It completes with what an
action passes to `Navigator.pop`, or with null when dismissed.

```dart
final confirmed = await showBifrostDialog<bool>(
  context: context,
  title: 'Delete user?',
  size: BifrostDialogSize.confirmation,
  content: (context) => const Text('This cannot be undone.'),
  actions: (context) => [
    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
  ],
);
```

### BifrostToast

A pill at the bottom, through the nearest `ScaffoldMessenger` (above the bottom bar in compact windows). A
tone other than neutral adds its icon, drawn in the toast's text colour, because the tone colours do not have
enough contrast on the inverse pill; the shape of the icon carries the tone.

```dart
BifrostToast.show(context, 'Saved', tone: BifrostTone.success);
BifrostToast.show(context, 'Deleted', actionLabel: 'Undo', onAction: undo);
```

### BifrostStatusPill and BifrostTone

A small pill with an icon and a label in the colour of its tone. `BifrostTone` is `neutral`, `success`,
`warning`, `error` or `info`; each has a default icon, and `icon:` replaces it. A status is never colour alone.

```dart
const BifrostStatusPill(label: 'Active', tone: BifrostTone.success)
```

### BifrostThemeModeControl

System, Light and Dark as a segmented control. The app keeps its own persistence: it passes the current
`ThemeMode` and stores what `onChanged` reports. When the three labels do not fit (a narrow window with large
text), it shows icons alone, keeping each label as tooltip and accessibility label. Pass `systemLabel`,
`lightLabel` and `darkLabel` to translate it. It reads its constraints with a `LayoutBuilder`, so do not put it
under `IntrinsicWidth` or `IntrinsicHeight`.

```dart
BifrostThemeModeControl(value: mode, onChanged: (m) => setState(() => mode = m))
```

### Window class helper

`context.bifrostWindowClass` returns a `BifrostWindowClass` (`compact`, `medium`, `expanded`, `wide`), and
`bifrostWindowClassFor(width)` does the same for a width. See [layout.md](layout.md).

## Testing

`package:bifrost_ui/testing.dart` has `loadBifrostFonts()`, which loads Geist and JetBrains Mono into the test
engine so that text renders as itself in widget tests and goldens. See [adopting.md](adopting.md).

See also: [principles](principles.md), [tokens](tokens.md), [layout](layout.md).
