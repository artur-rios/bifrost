import 'package:material_ui/material_ui.dart';

import '../theme/bifrost_colors.dart';
import '../tokens.g.dart';

/// A surface on the window's ground: the `background` colour and, when
/// [floating], rounded corners that clip what it holds.
class BifrostPanel extends StatelessWidget {
  const BifrostPanel({super.key, required this.child, this.floating = true});

  final Widget child;
  final bool floating;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BifrostColors.of(context).background,
      shape: floating
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(BifrostRadius.card),
            )
          : null,
      clipBehavior: floating ? Clip.antiAlias : Clip.none,
      child: child,
    );
  }
}
