import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'pages/actions.dart';
import 'pages/data.dart';
import 'pages/feedback.dart';
import 'pages/foundations.dart';
import 'pages/inputs.dart';
import 'pages/shell.dart';

void main() => runApp(const GalleryApp(heldDialogs: true));

/// The in-app mark the gallery's brand shows.
const String galleryMark = '../logos/heimdall/dist/flutter/mark.png';

/// The ids of the pages of the gallery, in order.
const List<String> galleryPages = <String>[
  'foundations',
  'actions',
  'inputs',
  'data',
  'feedback',
  'shell',
];

/// Shows every component of the design system, one page at a time.
class GalleryApp extends StatelessWidget {
  const GalleryApp({
    super.key,
    this.themeMode = ThemeMode.system,
    this.accent = BifrostAccents.heimdall,
    this.page = 'foundations',
    this.touchTargets,
    this.buttonFocus,
    this.fieldFocus,
    this.oneDestination = false,
    this.pageOwnsBar = false,
    this.footer = false,
    this.ownNavigation = false,
    this.heldDialogs = false,
    this.longTitle = false,
  });

  final ThemeMode themeMode;
  final BifrostAccent accent;

  /// One of [galleryPages].
  final String page;

  /// Null follows the platform.
  final bool? touchTargets;

  /// Focuses the first button of the Actions page.
  final FocusNode? buttonFocus;

  /// Focuses the "Focused" field of the Inputs page.
  final FocusNode? fieldFocus;

  /// Shows the shell of an app with a single place: the current page's
  /// destination alone, so no rail and no bar.
  final bool oneDestination;

  /// Draws the Shell page's app bar the way an app whose screens build their
  /// own [Scaffold] does: no `appBar:` on the shell, and [bifrostPageBar] in
  /// the page's own scaffold. The pixels are the shell's own.
  final bool pageOwnsBar;

  /// Shows the shell's footer: a bar under the page, as a music player keeps
  /// its playback bar.
  final bool footer;

  /// Draws the shell an app with its own navigation takes
  /// (`BifrostScaffold.withNavigation`): the gallery's [ShellNavigation],
  /// [shellNavigationWidth] wide, under the brand.
  final bool ownNavigation;

  /// Adds to the Feedback page the dialogs that hold: a form with a notice
  /// pinned above its actions (a refusal with a link, as a music player's tag
  /// editor shows) and a confirmation whose barrier does not close it.
  final bool heldDialogs;

  /// Gives the Shell page's app bar a title too long for one line in a
  /// compact window, which wraps onto a second.
  final bool longTitle;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bifrost gallery',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: BifrostTheme.light(accent: accent, touchTargets: touchTargets),
      darkTheme: BifrostTheme.dark(accent: accent, touchTargets: touchTargets),
      home: _Gallery(
        initial: galleryPages.indexOf(page).clamp(0, galleryPages.length - 1),
        themeMode: themeMode,
        buttonFocus: buttonFocus,
        fieldFocus: fieldFocus,
        oneDestination: oneDestination,
        pageOwnsBar: pageOwnsBar,
        footer: footer,
        ownNavigation: ownNavigation,
        heldDialogs: heldDialogs,
        longTitle: longTitle,
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({
    required this.initial,
    required this.themeMode,
    required this.buttonFocus,
    required this.fieldFocus,
    required this.oneDestination,
    required this.pageOwnsBar,
    required this.footer,
    required this.ownNavigation,
    required this.heldDialogs,
    required this.longTitle,
  });

  final int initial;
  final ThemeMode themeMode;
  final FocusNode? buttonFocus;
  final FocusNode? fieldFocus;
  final bool oneDestination;
  final bool pageOwnsBar;
  final bool footer;
  final bool ownNavigation;
  final bool heldDialogs;
  final bool longTitle;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  late int _index = widget.initial;

  static const List<BifrostDestination> _destinations = <BifrostDestination>[
    BifrostDestination(icon: Icons.palette_outlined, label: 'Foundations'),
    BifrostDestination(icon: Icons.touch_app_outlined, label: 'Actions'),
    BifrostDestination(icon: Icons.edit_note, label: 'Inputs'),
    BifrostDestination(icon: Icons.table_chart_outlined, label: 'Data'),
    BifrostDestination(icon: Icons.notifications_none, label: 'Feedback'),
    BifrostDestination(icon: Icons.dashboard_outlined, label: 'Shell'),
  ];

  @override
  Widget build(BuildContext context) {
    final body = switch (galleryPages[_index]) {
      'actions' => ActionsPage(focusNode: widget.buttonFocus),
      'inputs' => InputsPage(focusNode: widget.fieldFocus),
      'data' => const DataPage(),
      'feedback' => FeedbackPage(heldDialogs: widget.heldDialogs),
      'shell' => ShellPage(themeMode: widget.themeMode),
      _ => const FoundationsPage(),
    };

    final page = galleryPages[_index];
    final text = Theme.of(context).textTheme;
    // The Shell page shows the app bar an app keeps: restyled as the display
    // toolbar of the content panel from medium up.
    final appBar = page == 'shell' && !widget.pageOwnsBar ? _shellBar() : null;
    final brand = Padding(
      padding: const EdgeInsets.symmetric(vertical: BifrostSpace.s16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Image.asset(galleryMark, semanticLabel: 'Heimdall'),
          const SizedBox(width: BifrostSpace.s12),
          Text('Bifrost', style: text.titleMedium),
        ],
      ),
    );
    final footer = widget.footer ? const ShellFooter() : null;
    final shown = page == 'shell' && widget.pageOwnsBar
        ? Builder(
            builder: (context) => Scaffold(
              appBar: bifrostPageBar(context, _shellBar()),
              body: body,
            ),
          )
        : body;

    if (widget.ownNavigation) {
      return BifrostScaffold.withNavigation(
        navigation: ShellNavigation(
          places: _destinations,
          selected: _index,
          onSelected: (i) => setState(() => _index = i),
        ),
        navigationWidth: shellNavigationWidth,
        appBar: appBar,
        // The shell lays the brand out as wide as the panel: the mark starts
        // over the navigation's icons.
        brand: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: shellNavigationInset,
          ),
          child: brand,
        ),
        footer: footer,
        body: shown,
      );
    }

    return BifrostScaffold(
      destinations: widget.oneDestination
          ? <BifrostDestination>[_destinations[_index]]
          : _destinations,
      selectedIndex: widget.oneDestination ? 0 : _index,
      onDestinationSelected: (i) => setState(() => _index = i),
      appBar: appBar,
      brand: brand,
      footer: footer,
      body: shown,
    );
  }

  AppBar _shellBar() => AppBar(
    leading: IconButton(
      onPressed: () {},
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back),
    ),
    title: Text(widget.longTitle ? 'A long page title on two lines' : 'Shell'),
    actions: <Widget>[
      IconButton(
        onPressed: () {},
        tooltip: 'Search',
        icon: const Icon(Icons.search),
      ),
      IconButton(
        onPressed: () {},
        tooltip: 'More',
        icon: const Icon(Icons.more_vert),
      ),
    ],
  );
}
