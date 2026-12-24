import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Room a labelled segment needs besides its text: the padding either side of
/// the content, the icon and the gap after it, with a margin. The segments of a
/// [SegmentedButton] share the width of the widest.
const double _segmentChrome = 72;

/// System, Light and Dark as a segmented control. The app keeps its own
/// persistence: it passes the current [value] and stores what [onChanged]
/// reports.
///
/// When the three labelled segments do not fit the width they are given (a
/// narrow window with a large text scale), the control shows icons alone, each
/// keeping its label as tooltip and semantics label.
class BifrostThemeModeControl extends StatelessWidget {
  const BifrostThemeModeControl({
    super.key,
    required this.value,
    required this.onChanged,
    this.systemLabel = 'System',
    this.lightLabel = 'Light',
    this.darkLabel = 'Dark',
  });

  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;
  final String systemLabel;
  final String lightLabel;
  final String darkLabel;

  @override
  Widget build(BuildContext context) {
    final entries = <(ThemeMode, IconData, String)>[
      (ThemeMode.system, Icons.brightness_auto, systemLabel),
      (ThemeMode.light, Icons.light_mode, lightLabel),
      (ThemeMode.dark, Icons.dark_mode, darkLabel),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final labelled = _fits(context, constraints.maxWidth, entries);

        return SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          segments: <ButtonSegment<ThemeMode>>[
            for (final (mode, icon, label) in entries)
              ButtonSegment<ThemeMode>(
                value: mode,
                icon: Icon(icon, semanticLabel: labelled ? null : label),
                label: labelled ? Text(label, maxLines: 1) : null,
                tooltip: labelled ? null : label,
              ),
          ],
          selected: <ThemeMode>{value},
          onSelectionChanged: (selection) => onChanged(selection.first),
        );
      },
    );
  }

  bool _fits(
    BuildContext context,
    double maxWidth,
    List<(ThemeMode, IconData, String)> entries,
  ) {
    if (!maxWidth.isFinite) return true;

    final theme = Theme.of(context);
    final style =
        theme.segmentedButtonTheme.style?.textStyle?.resolve(<WidgetState>{}) ??
        theme.textTheme.labelLarge;
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 0.0;
    for (final (_, _, label) in entries) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      widest = max(widest, painter.width);
      painter.dispose();
    }

    return entries.length * (widest + _segmentChrome) <= maxWidth;
  }
}
