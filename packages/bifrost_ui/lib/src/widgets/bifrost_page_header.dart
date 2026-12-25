import 'package:material_ui/material_ui.dart';

import '../layout/window_class.dart';
import '../theme/bifrost_colors.dart';
import '../tokens.g.dart';

/// The title of a page, with an optional subtitle and its actions. The title is
/// in the display style of the window class. From medium up the actions sit at
/// the right of the title (at most half the width, wrapping when they need
/// more); in compact windows they sit below it.
class BifrostPageHeader extends StatelessWidget {
  const BifrostPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const <Widget>[],
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final windowClass = context.bifrostWindowClass;
    final text = Theme.of(context).textTheme;
    final titleStyle = switch (windowClass) {
      BifrostWindowClass.compact => text.displaySmall,
      BifrostWindowClass.medium => text.displayMedium,
      _ => text.displayLarge,
    };

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(header: true, child: Text(title, style: titleStyle)),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: BifrostSpace.s4),
          Text(
            subtitle!,
            style: text.bodyMedium?.copyWith(
              color: BifrostColors.of(context).muted,
            ),
          ),
        ],
      ],
    );
    if (actions.isEmpty) return heading;

    final wrapped = Wrap(
      spacing: BifrostSpace.s8,
      runSpacing: BifrostSpace.s8,
      alignment: windowClass == BifrostWindowClass.compact
          ? WrapAlignment.start
          : WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: actions,
    );
    if (windowClass == BifrostWindowClass.compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          heading,
          const SizedBox(height: BifrostSpace.s12),
          wrapped,
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(child: heading),
          const SizedBox(width: BifrostSpace.s16),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
            child: wrapped,
          ),
        ],
      ),
    );
  }
}
