import 'package:material_ui/material_ui.dart';

import '../theme/bifrost_colors.dart';
import '../tokens.g.dart';

/// A surface on the window's ground: the `background` colour and, when
/// [floating], rounded corners that clip what it holds.
///
/// Flipping [floating] keeps what the panel holds: [Material] is given a
/// shape in both forms, square and unclipped when not floating, so it builds
/// the same interior around the child. The corners animate between rounded
/// and square, as [Material] animates a change of shape.
class BifrostPanel extends StatelessWidget {
  const BifrostPanel({super.key, required this.child, this.floating = true});

  final Widget child;
  final bool floating;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BifrostColors.of(context).background,
      // Without a shape Material builds a different interior, and the child
      // would be moved to a new surface when floating changes.
      shape: RoundedRectangleBorder(
        borderRadius: floating
            ? BorderRadius.circular(BifrostRadius.card)
            : BorderRadius.zero,
      ),
      clipBehavior: floating ? Clip.antiAlias : Clip.none,
      child: child,
    );
  }
}
