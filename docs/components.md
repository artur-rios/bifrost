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
`<page>_<light|dark>_<360|768|1440>.png`. The open overlays and the focus states have their own, at 360 and
1440: [a confirmation](../gallery/test/goldens/confirmation_dialog_light_1440.png),
[a form dialog](../gallery/test/goldens/form_dialog_light_360.png),
[a toast](../gallery/test/goldens/toast_light_1440.png), [a menu](../gallery/test/goldens/menu_light_1440.png)
and [the focus strip](../gallery/test/goldens/focus_strip_light_1440.png) (a focused button, checkbox, list
tile and selected segment), plus [a shell with one
destination](../gallery/test/goldens/shell_one_destination_light_1440.png) and
[the sliders](../gallery/test/goldens/sliders_light_360.png), at the end of the inputs page,
[controls taller than one line](../gallery/test/goldens/tall_controls_light_360.png), at the end of the
actions page, and
[a form with a notice](../gallery/test/goldens/dialog_notice_light_360.png) at 360, 768 and 1440.

## What the theme covers

`BifrostTheme.light(accent: ...)` and `BifrostTheme.dark(accent: ...)` theme these, all in both themes:

- Actions: filled, outlined and text buttons (pills), icon buttons, the floating action button. A button or
  a segmented button that grows taller than one line (a label that wraps, segments stacked with
  `direction: Axis.vertical`) keeps the corners of a one-line control, half the control's height, rather
  than turning into an oval; chips and the floating action button, whose labels do not wrap, stay pills.
  The buttons are padded `BifrostSpace.s8` above and below the label, so a label that wraps or is set large
  never touches the edge. A one-line button keeps the control's height at the default text size; from a text
  scale of about 1.45 (touch targets) or 1.27 (without) one line and that room are taller, and so is the
  button: 60 px at twice the text size.
- Inputs: text fields and selects, checkbox, radio, switch, segmented buttons, chips, the search bar,
  sliders.
- Surfaces: cards, dialogs, bottom sheets, menus, popup menus, tooltips, snack bars.
- Navigation: app bar, navigation bar, navigation rail, drawer, tabs.
- Data: list tiles, data tables, progress indicators, dividers, badges, scrollbars.

The text theme is the type scale of the token file, in Geist, in all fifteen slots: the display slots are
the three display sizes; `headlineLarge`, `headlineMedium`, `headlineSmall` and `titleLarge` the headline;
`titleMedium` the title; `titleSmall` the strong body; `bodyLarge` and `bodyMedium` the body; `bodySmall`
the small style; `labelLarge` the button; `labelMedium` the small style at the strong body's weight; and
`labelSmall` the label. Text is centred in its line box (even leading). The colours are in
`BifrostColors`.

The label style (table headers, overlines) is not uppercase: a text style cannot change case, and the package
does not rewrite an app's strings, so a header reads as the app writes it. The CSS output sets no
`text-transform` either.

Things an adopter should know, because they differ from stock Material:

- A text field's label stays on the outline.
- In dark mode dialogs, bottom sheets and menus use the `surface` tone, one step above `background`.
- A light card is `raised`, not `surface`. What sits on a card (the tonal button, the container roles of
  the colour scheme, the neutral status pill, the search bar, a switch's track when off) is the
  `container` tone, one step past the card in both themes (see
  [the surface ladder](tokens.md#the-surface-ladder)).
- A selected list tile is itself `container`, so a `container` fill inside it (a neutral pill, a tonal
  button) does not show, and an unchecked checkbox or radio outline (`fieldBorder`) falls under 3:1 on it
  in light. Keep pills and tonal buttons out of rows that can be selected, and leave `selected` unset on a
  `CheckboxListTile` or `RadioListTile`: its control already shows the choice.
- A switch's thumb is `muted` when off, on the `container` track with a `fieldBorder` outline.
- A slider is Material's classic one: a round thumb and the filled part in the accent on a thin track
  (`BifrostSizes.sliderTrack`, 4 px) with round ends. The unfilled part is `fieldBorder`, the outline of an
  unchecked checkbox or radio, so every unfilled control reads alike: 3:1 or more on the panel tones a slider
  sits on, 2.90:1 on the light `container`, as those outlines are. Its hit area is its whole box,
  `BifrostSizes.minTarget` (48 px) high, the height of its overlay, the circle drawn around a hovered, dragged
  or focused thumb. A secondary value (`secondaryTrackValue`, a buffered range) is drawn in the tone halfway
  between the unfilled part and the fill. Disabled, the thumb is `muted` and the track dimmed. A slider with
  divisions shows its value as it moves only when the app passes a `label`: the value indicator takes the
  tooltip's colours and text style, in Material's own shape. A slider needs no `SliderTheme`: an app drops
  its own.
- A data table's columns are `BifrostSpace.s24` apart, not Material's 56, so a four-column table fits a
  medium window.
- The headline is one size, 21/28 (`BifrostTypeScale.headline`), in every window class. The display style has three sizes (compact,
  medium, expanded), and `BifrostPageHeader` and `BifrostScaffold` pick the right one.
- Focus, drawn three ways (the principles say why):
  - Buttons of every kind, the floating action button and chips: a 2 px accent ring
    (`BifrostSizes.focusRing`) 2 px outside the edge (`BifrostSizes.focusOffset`). The ring paints outside
    the button, so it changes neither its size nor its layout, and on a filled button it sits on the page,
    not on the fill.
  - A segmented control: the same ring around the whole control (Material draws its segments as plain
    rectangles), and the focus overlay on the focused segment. A focused selected segment drops its accent
    tint and draws its label and check in the text colour, the gated pair on the overlay; the tint and
    the accent come back when the focus leaves. While it has the focus the check (or, in
    `BifrostThemeModeControl`, which shows no check, the filled glyph) still marks it as selected.
  - Text fields and selects: the outline turns accent and `BifrostSizes.focusRing` wide, on the field's
    edge.
  - Checkboxes, radios, switches, sliders (around the thumb), list tiles, table rows, navigation bar and rail
    items, tabs and menu items: the focus overlay, the text colour at the `focusOverlay` opacity
    (`BifrostColors.focusOverlay`, also `ThemeData.focusColor`). Text on it is gated at 4.5:1; muted text on
    it is not, and is lower.
- The selected segment of a segmented control is drawn in the accent on the accent tint, so its state is
  not carried by the tint alone.
- A selected list tile reads in the text colour, title and subtitle alike, on the `container` tone. A list
  tile's leading and trailing text is the small style in `muted`.
- Dividers and `ThemeData.dividerColor` are the `border` colour.
- A dialog is at least 280 px wide (Material's own minimum), however short its content, and at most
  `BifrostSizes.dialogMax` (560 px): the theme's `DialogThemeData.constraints` caps every `Dialog`. An app
  with a wider dialog of its own (a library manager's table) passes `Dialog(constraints: …)`, which wins.
- A text field with a prefix or suffix icon is as high as one without.
- `bodyLarge`, the text style inside a text field, has a 24 px line (the body token says 22) so that a text
  field and Material's dropdown draw the same 44 or 48 px outline. `bodyMedium` is the body token.
- Navigation labels use the `navLabel` type style (12 on 16). Bar labels stay on one line and end in an
  ellipsis instead of wrapping mid-word; collapsed-rail labels take up to two lines (see
  [layout.md](layout.md)).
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
`SnackBar`, `showBifrostDialog` shows an `AlertDialog`, the link button is a `TextButton`, and the theme-mode
control is a `SegmentedButton`.
None replaces its Material widget with a look-alike.

The examples below are fragments: `context` is the one of a widget under a `MaterialApp` that uses a Bifrost
theme.

### BifrostScaffold

The shell of an app. From one list of destinations it builds a bottom bar in compact windows, a rail in a
floating panel from medium up, and a wider rail with labels (and your `brand`) in expanded and wide windows.
Each destination takes the `key` your tests already use. An app whose navigation is a widget of its own takes
`BifrostScaffold.withNavigation` instead (see [An app's own navigation](#an-apps-own-navigation)).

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
a sheet with the rest (`moreLabel` and `moreIcon` change it). With a single destination there is no bar and
no rail, since one destination is not navigation; from medium up the ground, the content panel and the
toolbar stay. The body sits in a `SafeArea`.

`selectedIndex` is inside the list, or null when the screen is under no destination (a form opened from one,
say). With null the rail and the sidebar highlight nothing, and the compact bar with a More item shows More
selected, its sheet marking no tile. The compact bar without a More item draws every destination unselected,
but Material's `NavigationBar` cannot select none: it is given the first, which a screen reader still
announces as selected.

The `AppBar` is kept and lined up with the page inset (`context.bifrostPageInset`): its title, or its leading
icon's glyph, starts at the inset and its last action's glyph ends at it; see
[layout](layout.md#the-page-inset). Pad the page's own content by the same inset.

From medium up a `Text` title too wide for one line in the room the bar leaves it steps down rather than
being cut: from the full display size to the medium one (expanded and wide windows), then to the standard
bar's headline, the theme's `appBarTheme.titleTextStyle`; only a title too long even for the headline ends
in an ellipsis. The toolbar keeps its height. A title that is another widget (or a `Text.rich` holding a
`WidgetSpan`), a `Text` whose own style sets a font size or does not inherit, and an `AppBar` with its own
`titleTextStyle` are drawn as given: fitting them is the app's part. See
[layout](layout.md#how-each-part-adapts).

In a compact window, and in a short one, the bar keeps the standard form, and a `Text` title too wide for one
line in the room the bar leaves it wraps onto a second line before it is cut; only a title too long for two
lines ends in an ellipsis, after the second. Two lines of the headline fill the standard 56 px toolbar, so the
bar keeps its height and a title that fits one line draws as it always did; only at a larger text size, when
the title's two lines are taller than the toolbar, does the toolbar grow to hold them, and only for a title
that wraps. The leading widget and the actions stay centred on it, and a `bottom:` (a `TabBar`) stays under
it. The height is read before layout, from the window: its width less the safe area, the page inset, the
leading box (an implied back button included), one 48 px target per action and the title spacing. A bar
narrower than that (in the panel beside the rail of a short window, or with an action wider than a target)
wraps its title only onto the lines its height holds. The estimate is also too generous where it cannot see
what takes room: a screen's own `Scaffold(drawer:)` menu button, the end-drawer button `AppBar` adds when it
has no `actions`, and the sides a notched device's screen bar loses under the shell's `SafeArea`; there a
title at a larger text size stays on one line, cut as before. It is too cautious where an action is narrower
than a target (a spacer, a small avatar): at a larger text size the bar may grow for two lines while the title
in fact fits one. Either way, an app that needs the exact bar gives its `AppBar` its own `toolbarHeight`,
which Bifrost then leaves alone. The same titles are drawn as given as from medium up,
and so are a `Text` that sets its own `maxLines`, `overflow` or `softWrap` and an `AppBar` with its own
`toolbarHeight`. The full-screen form of a dialog wraps its title by the same rule.

To do this the shell draws, in every window class, a copy of the app's `AppBar`, with the same key and
arguments, the bar's metrics (toolbar height, title style, spacing, leading width, padding after the actions)
as its own arguments where the app set none, and from the medium class up the title wrapped. A test that
finds the bar by identity (`find.byWidget(bar)`) no longer matches it; one by type or key does. The metrics
are arguments, not a `Theme` around the bar, so that a dialog, a menu or a sheet opened from one of its
actions (which captures the themes around the action) draws as one opened from the page; Bifrost's dialogs
are also opened from just outside the bar, past the icon and text themes Material's `AppBar` puts around its
actions, so a form opened from a bar's gear has the same close button as any other. A `Text` title is remounted when the window crosses between the
standard form (compact or short) and the display form, which a stateless `Text` does not show; any other
title widget (a search field, say) is never wrapped, so never remounted.

The scaffold resolves a window class (its `windowClass:` argument, else the width) and publishes it to
everything under it through a `BifrostWindowClassScope`; see [Window class](#window-class).

#### A footer

`footer:` is a bar the shell keeps under the page at every window size, a music player's playback bar for
one. Null, the default, leaves the shell as it was.

```dart
BifrostScaffold(
  destinations: destinations,
  selectedIndex: index,
  onDestinationSelected: (i) => setState(() => index = i),
  footer: const PlaybackBar(),
  body: const LibraryPage(),
)
```

- In a compact window it spans the window above the bottom bar, with a line of the `border` colour above it
  (the footer starts under it, so its first row is its own) and another between it and the bar, as the bar has
  alone. The bar keeps clear of the system's bottom inset; without a bar (a single destination) the footer
  does.
- From medium up it is a floating panel of its own (a `BifrostPanel`) under the rail and the content panel:
  from the rail's left edge to the content's right edge, `BifrostSizes.panelGap` below them and from the
  window's edges, inside the same safe area.
- Its height is the footer's own; when it grows, the body shrinks. In a compact window the body ends on the
  footer's line; from medium up the content panel ends `BifrostSizes.panelGap` above the footer's panel.
- It paints no background of its own: the shell's surface is behind it, the bar's in a compact window and the
  panel's from medium up. Its ink draws on that surface.
- Snack bars (`BifrostToast` included) float above it.
- A footer that comes and goes (null, then a widget) rebuilds the compact navigation bar, and keyboard focus
  on one of its destinations is lost: an app keeps its footer in place and changes what is in it.
- Its State is kept when the window changes class, as the body's is: a playing animation or a slider being
  dragged is not reset. It reads the shell's window class (`context.bifrostWindowClass`,
  `context.bifrostPageInset`).
- A footer that is there but takes no height (a playback bar with nothing loaded above an activity strip with
  nothing running, kept mounted for their timers and the way they animate in) takes no room: from medium up
  the gap under its panel is the footer's own height up to `BifrostSizes.panelGap`, so the panels end one gap
  from the window's bottom, and the gap grows with a footer that animates in, full from 8 px of footer up.

#### An app's own navigation

`BifrostScaffold.withNavigation` is the shell for an app whose navigation is a widget of its own rather than
a list of destinations: a list that grows (one entry per library, per mailbox), entries in groups with a
divider between them, entries with a badge or a menu of their own, a tree of folders. A `BifrostDestination`
carries an icon, a selected icon, a label and a key, and Material's rail can neither draw a divider between two
destinations nor give one a context menu. The app keeps its widget and gets everything else the shell gives.

```dart
BifrostScaffold.withNavigation(
  navigation: const LibraryMenu(),
  navigationWidth: 256,
  brand: const AlexandriaBrand(),
  appBar: AppBar(title: const Text('Library')),
  footer: const ActivityStrip(),
  body: const LibraryPage(),
)
```

- `navigation` (required) is the app's widget, and `navigationWidth` (required, finite and above zero) the
  width of its panel: the app's own number, as its artwork is. The shell does not measure the widget, which
  a navigation built on a `LayoutBuilder` could not answer.
- The shell neither clamps the panel nor asserts on the window, which it cannot know when it is built: the
  app's minimum window must be wider than `navigationWidth` plus the three gaps around the panels
  (`3 × BifrostSizes.panelGap`, 24 px), by as much as it wants for its page.
- What it draws, at every window class, the compact one included, is the floating layout: the `ground`; a
  `BifrostPanel` `navigationWidth` wide holding the `brand` (when given) and under it the navigation, which
  takes the rest of the panel's height; `BifrostSizes.panelGap`; the page's panel with the `appBar` (drawn as
  the stock shell draws its own, through `bifrostPageBar`) and the `body` under it; the `footer` as a panel
  across both under them, as in the stock shell. Toasts float above the footer, the status bar takes the
  ground's style, and the window class (`windowClass:`, else the width's) is published to everything under
  it.
- There is no rail, no bottom bar and no More. It does not fold into a bottom bar in a compact window: the
  shell cannot fold a widget it knows nothing about. This shell is for an app whose window is never compact,
  a desktop app with a minimum window size.
- The brand heads the navigation's panel where the stock sidebar's brand sits, with the same gap under it,
  laid out exactly `navigationWidth` wide and as tall as it asks. The shell does not align or clip it: what it
  draws in a narrow panel (the mark alone, centred by the app) or a wide one (the mark and the name, at the
  inset of the app's entries) is the app's. It stays while the navigation under it scrolls. Without a brand
  the navigation starts at the panel's top.
- The navigation's panel hides the route's primary scroll controller from it, as the rail's does, so the
  body's list keeps it to itself: a navigation that scrolls takes its own controller or none.
- The navigation reads the window class from the shell's scope (`context.bifrostWindowClass`), as the body,
  the brand and the footer do; it gets no builder. Its State, the body's and the footer's are kept when the
  window is resized and when `navigationWidth` or `windowClass:` changes.
- `destinations` is empty, `selectedIndex` null and `onDestinationSelected` does nothing; `moreLabel`,
  `moreIcon` and `maxBarItems`, which only fold destinations, are not taken.

The entries are the app's to draw, from the theme and the tokens: each one `InkWell` 48 px high
(`BifrostSizes.minTarget`: the tap target, the click cursor, the focus and its highlight) with the label beside
the icon, the selected entry's `BifrostColors.container` fill `BifrostSizes.navItem` (46 px) high inside it as
an `Ink`, the rail's icon and label styles (`NavigationRailTheme`), and one `Semantics(container: true,
button: true, selected: …)` around it; a `Divider` between groups (in a `ListView.separated`, so a screen
reader counts the places, not the divider) and a `Badge` for a count. The gallery's Shell page has one,
`ShellNavigationEntry` in `gallery/lib/pages/shell.dart` (`shell_own_navigation` goldens).

#### When a screen owns its bar

An app whose screens each build their own `Scaffold(appBar: …)`, placed as the shell's `body` (through a
router, say), passes no `appBar:` to the shell and wraps each screen's bar in `bifrostPageBar`:

```dart
Scaffold(
  appBar: bifrostPageBar(context, AppBar(title: const Text('Accounts'), actions: [...])),
  body: const AccountList(),
)
```

It is what the shell does to its own `appBar:`, the same function: the title, the leading glyph (an implied
back button included) and the last action's glyph on the page inset; the display title, stepped down when it
does not fit, and the taller toolbar from medium up; the standard form in a compact window and in a short one,
its long title on two lines.
Call it with a `context` under the shell, the screen's `build` context: it reads the window class from the
shell's `BifrostWindowClassScope`, and whether the window is short (the keyboard counted) from the shell too,
since a `Scaffold` hides the keyboard from its body. Outside a shell it reads the width's class and the
`MediaQuery` it is called under, where a `Scaffold` above it hides the keyboard. A route on the root navigator
(a full-screen dialog, a go_router route whose `parentNavigatorKey` is the root's) is outside the shell and
gets the width's class, not the shell's `windowClass:`; so does a `context` above the shell.

An `AppBar` with its own `toolbarHeight`, spacing or `bottom:` keeps them, as in the shell. A `TabBar` in
`bottom:` moves in with the toolbar row: its edges sit 12 px outside the page inset, where the leading
button's box starts, not on it; fixed tabs share that width and a scrollable bar adds Material's own start
padding, so no tab label lines up with the inset. Its `DefaultTabController` stays above the screen's
`Scaffold`, around the bar and the `TabBarView`. The screen's `Scaffold` takes the theme's background, the
panel's own colour.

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

The three states of a page that has no content yet. All three are centred. Give the loading state a
`label`: it is announced to assistive technology, and Material has no word of its own to fall back on. An
app that reserves its content's space with a skeleton of its own keeps that skeleton; 0.1.0 has none.

The error state's retry button is a convenience (`onRetry`, `retryLabel`). To show something else (a
retry that is disabled while one is in flight, a link to a status page), pass it as `action`: it takes the
button's place.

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

BifrostErrorState(
  title: 'Could not load users',
  action: FilledButton(onPressed: retrying ? null : reload, child: const Text('Try again')),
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

### showBifrostDialog, showBifrostDialogRoute and BifrostDialogLayout

A centred dialog from medium up. In compact windows a `BifrostDialogSize.form` (the default) is a full-screen
dialog with a close button and its actions full width at the bottom, one under another with the primary
(the last) lowest; a `BifrostDialogSize.confirmation` is a bottom sheet with its actions stacked full width,
which stay at its bottom while a content taller than the window scrolls above them.
It completes with what an action passes to `Navigator.pop`, or with null when dismissed. The window class
is read where the dialog is opened (see [Window class](#window-class)).

All three (the dialog, the full-screen dialog and the bottom sheet) open on the root navigator, so one opened
from a screen in a shell with a navigator of its own (go_router's `ShellRoute`) covers the whole window, the
shell's bottom bar included: nothing under it can be tapped while it is open. `useRootNavigator: false` opens
it on the navigator nearest `context` instead, inside the shell's panel; it is `showDialog`'s own parameter of
that name, and both `showBifrostDialog` and `showBifrostDialogRoute` take it. Close it from an action with
the action's own `BuildContext`, as the examples here do: a context kept from the screen under the shell pops
the shell's page, not the dialog, and what is provided only below the shell is not there for the dialog's
content. The bottom sheet keeps clear of the status bar: content taller than the window scrolls below it.

A centred dialog's actions stand in one row at the end, as Material's `AlertDialog` puts them, when they fit
one row; when they do not (long labels, several actions, a larger text size), they stack full width, one under
another in their order, `BifrostSpace.s8` apart, the primary (the last) lowest, as on a phone's sheet.

A full-screen form's title wraps onto a second line before it is cut, and ends in an ellipsis after the
second. Two lines of the headline fill the standard 56 px bar, so the bar keeps its height and a one-line
title draws as it always did; only a larger text size, which makes two lines taller than the bar, grows the
bar to hold them. The close button stays centred on the bar. A page bar in a compact window wraps its title
the same way (see [BifrostScaffold](#bifrostscaffold)).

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

When the actions depend on the content (a Delete that waits for a typed name, a Save that waits for a
valid form), build both in one widget of your own: `showBifrostDialogRoute` opens the route for the
caller's window class and runs `builder` in it, and `BifrostDialogLayout` lays out the title, the content
and the actions the way `showBifrostDialog` does. `showBifrostDialog` is these two.

```dart
final deleted = await showBifrostDialogRoute<bool>(
  context: context,
  size: BifrostDialogSize.confirmation,
  builder: (context) => const DeleteScopeDialog(),
);

// In DeleteScopeDialog's state:
@override
Widget build(BuildContext context) {
  return BifrostDialogLayout(
    title: 'Delete scope?',
    size: BifrostDialogSize.confirmation,
    content: TextField(onChanged: (v) => setState(() => typed = v)),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
      FilledButton(
        onPressed: typed == scopeName ? () => Navigator.pop(context, true) : null,
        child: const Text('Delete'),
      ),
    ],
  );
}
```

`BifrostDialogLayout` takes a `windowClass:` too, for a test or a gallery that wants one form whatever the
window.

#### A notice above the actions

`BifrostDialogLayout(notice: …)` pins a part between the scrolling content and the actions, in all three
forms, for a line that must be seen without scrolling however long the form: a refusal ("This app is not
allowed to change these files" with an "Open settings" link), a progress line. It sits at the content's
keyline and as wide as the content: in the centred dialog it stands in `AlertDialog`'s actions area, above
the action row, `BifrostSpace.s16` over it (the row or stack rule above applies to the actions alone), and
wraps within the width the title, the content and the actions set, so a refusal that appears after Save does
not widen the dialog; in the full-screen form and the sheet it stands above the actions at the bottom.

It is read after the content and before the actions, and it is a live region: a screen reader reads it out
when it appears or changes, without moving the focus. Change a progress line at a human pace (per file, not
per byte), or the reader repeats itself.

A notice takes at most a third of the room the dialog's body really has (the window less the bar, the
keyboard and the safe area), and less when the content would keep under two touch targets
(`BifrostSizes.minTarget` × 2): a taller one (a long refusal at twice the text size) scrolls within its share
by itself, so that it never pushes the content or the actions out of the window, and its first lines always
show. Without a notice every dialog draws as before. The gallery's Feedback page has a form with one
(`dialog_notice` goldens).

#### A form that must not close while it works

A form that writes (files, a server) must not close mid-write, and returns what it wrote. Three switches,
one per way out:

- The system's back and the full-screen form's close button: a `PopScope` above the layout. The close button
  asks the route as the back does (`Navigator.maybePop`), so `PopScope(canPop: false)` keeps the form, and its
  `onPopInvokedWithResult` runs for a tap on the close button as for the back: an app that pops with its own
  result there gets that result from either.
  Any `PopScope`, `Form(canPop:)` or `WillPopScope` in the route governs the close button so.
- The look of the close button: `BifrostDialogLayout(canClose: false)` disables it (announced as disabled,
  its tooltip kept). The app says it because the route tells no one when a `PopScope`'s `canPop` changes
  (`ModalRoute.popDispositionOf` never notifies), so the button cannot follow the scope by itself.
  `canClose: false` alone leaves the system's back able to close the form: only the `PopScope` holds that. It
  has no effect on the centred dialog and the sheet, which have no close button.
- The barrier and Escape: `showBifrostDialogRoute(barrierDismissible: false)` (and `showBifrostDialog`'s)
  keeps a tap outside the centred dialog, a tap on the barrier or a drag down of the compact sheet, and the
  Escape key in all three forms, from closing it. The sheet then shows no drag handle, and its title keeps
  `BifrostSpace.s24` from the rounded top edge. The full-screen form has no barrier to tap, but the flag holds
  Escape there too. With the default `true`, a barrier tap and Escape already ask the `PopScope` (both go
  through `Navigator.maybePop`). Whether the `PopScope` holds the sheet's drag depends on the Material
  library: material_ui 1.13.0 and later close a dragged sheet through `Navigator.maybePop`, 1.11.x pops it
  outright, and Bifrost allows `^1.11.0`. A form that must not be dragged away passes
  `barrierDismissible: false`. The flag holds for the dialog's whole life, not only while it works, so the
  form offers a Cancel of its own.

```dart
final written = await showBifrostDialogRoute<int>(
  context: context,
  barrierDismissible: false,
  builder: (context) => const TagEditor(),
);

// In TagEditor's state:
@override
Widget build(BuildContext context) {
  return PopScope(
    canPop: !busy,
    child: BifrostDialogLayout(
      title: 'Edit tags',
      content: fields,
      notice: refused ? const RefusalLine() : null,
      canClose: !busy,
      actions: [
        TextButton(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: busy ? null : save, child: const Text('Save')),
      ],
    ),
  );
}

Future<void> save() async {
  setState(() => busy = true);
  try {
    final count = await writeTags();
    if (mounted) Navigator.pop(context, count);
  } finally {
    if (mounted) setState(() => busy = false);
  }
}
```

### BifrostToast

A toast at the bottom, through the nearest `ScaffoldMessenger`. In compact windows it spans the window less
`BifrostSpace.s16` (16 px) each side, above the bottom bar; from medium up it is at most
`BifrostSizes.dialogMax` wide and centred, the same `BifrostSpace.s16` above the window's edge. Its corners are half the height of a one-line toast: one line is a
pill, and a message that wraps is a rounded box whose text stays clear of the corners. A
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

### BifrostLinkButton

An inline action on a keyline: a "Change details" beside a heading, a row of actions under a card's text.
It is a `TextButton` (`TextButton.icon` with an `icon:`) whose label, or icon, starts at the leading edge
of its box, so it lines up with the text around it; a `TextButton` puts its label 22 px in. Hover and press
underline the label and paint nothing outside it. Keyboard focus draws the ring the other buttons have,
which, like theirs, extends up to 4 px past the box (2 px of gap, 2 px of ring): leave it the usual room, and do
not clip it. The whole box taps, and nothing outside it: at least 48 by 48 under the touch theme, as high as
a text button under the desktop one.

```dart
BifrostLinkButton(onPressed: edit, label: const Text('Change details'))
BifrostLinkButton(onPressed: invite, icon: const Icon(Icons.add), label: const Text('Add a member'))
```

A dialog's actions and a toolbar keep `TextButton`, whose padding is part of their layout.

### BifrostThemeModeControl

System, Light and Dark as a segmented control. The app keeps its own persistence: it passes the current
`ThemeMode` and stores what `onChanged` reports. When the three labels do not fit (a narrow window with large
text), it shows icons alone, keeping each label as tooltip and accessibility label. The selected mode's
glyph is filled and the other two are outlined, in both layouts, so the choice does not rest on colour and
stays visible while the selected segment has the focus (which drops its tint). Pass `systemLabel`,
`lightLabel` and `darkLabel` to translate it. It reads its constraints with a `LayoutBuilder`, so do not put it
under `IntrinsicWidth` or `IntrinsicHeight`.

```dart
BifrostThemeModeControl(value: mode, onChanged: (m) => setState(() => mode = m))
```

### Window class

`context.bifrostWindowClass` returns a `BifrostWindowClass` (`compact`, `medium`, `expanded`, `wide`): the
class of the nearest `BifrostWindowClassScope`, else the class of the window's width.
`bifrostWindowClassFor(width)` gives the class of a width. `BifrostScaffold` places the scope; an app
without it can place one itself:

```dart
BifrostWindowClassScope(
  windowClass: width < 840 ? BifrostWindowClass.compact : BifrostWindowClass.expanded,
  child: page,
)
```

`BifrostWindowClassScope.maybeOf(context)` reads the scope alone, null when there is none. See
[layout.md](layout.md).

### Text styles

The type scale has two styles the `TextTheme` has no slot for. `BifrostTextStyles.mono` is JetBrains Mono
(code, identifiers, keys) and `BifrostTextStyles.bodyStrong` the body at its strong weight. Neither sets a
colour, so they take the ambient one:

```dart
Text(apiKey, style: BifrostTextStyles.mono)
```

Every entry of the scale is also in `BifrostTypeScale` (size, line height, weight, tracking), for example
`BifrostTypeScale.navLabel`, the style of navigation labels.

Every style of the theme names the bundled JetBrains Mono as its `fontFamilyFallback`, so a glyph Geist
lacks (✓, ⋮, ✕; Geist has → and …) is drawn from the mono before the platform's fonts, and the web fetches no
fallback font from a CDN for it. An app that bundles a font of its own (emoji) gives the theme its families
(`BifrostTheme.light(…, fontFamilyFallback: […])`), and every style of the theme falls back to them after
the mono; the two static styles above take them with `copyWith`. See
[adopting.md](adopting.md#2-the-theme).

## Static pages

`package:bifrost_ui/static.dart` has the generated CSS as Dart strings, `bifrostCss` (both themes) and
`bifrostAccentCss` (one per app, by name), for a page the app writes outside its Flutter view (a loading
or error page, generated HTML) from the same tokens. It imports nothing from Flutter, so a script run with
`dart run` can use it. See [adopting.md](adopting.md).

## Testing

`package:bifrost_ui/testing.dart` has `loadBifrostFonts()`, which loads Geist and JetBrains Mono into the test
engine so that text renders as itself in widget tests and goldens. See [adopting.md](adopting.md).

See also: [principles](principles.md), [tokens](tokens.md), [layout](layout.md).
