import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'pages/actions.dart';
import 'pages/data.dart';
import 'pages/feedback.dart';
import 'pages/foundations.dart';
import 'pages/inputs.dart';
import 'pages/shell.dart';

void main() => runApp(const GalleryApp());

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
  });

  final int initial;
  final ThemeMode themeMode;
  final FocusNode? buttonFocus;
  final FocusNode? fieldFocus;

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
      'feedback' => const FeedbackPage(),
      'shell' => ShellPage(themeMode: widget.themeMode),
      _ => const FoundationsPage(),
    };

    return BifrostScaffold(
      destinations: _destinations,
      selectedIndex: _index,
      onDestinationSelected: (i) => setState(() => _index = i),
      brand: const Padding(
        padding: EdgeInsets.all(BifrostSpace.s16),
        child: Text('Bifrost'),
      ),
      body: body,
    );
  }
}
