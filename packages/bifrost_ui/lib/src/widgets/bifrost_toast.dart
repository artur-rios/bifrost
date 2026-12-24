import 'package:material_ui/material_ui.dart';

import '../layout/window_class.dart';
import '../theme/bifrost_colors.dart';
import '../tokens.g.dart';
import 'bifrost_tone.dart';

const double _toastIconSize = 18;

/// Shows toasts: the theme's floating inverse pill, through the nearest
/// [ScaffoldMessenger]. In a compact window it spans the window less its
/// margins and the [Scaffold] places it above the bottom bar; from medium up it
/// is at most as wide as a dialog, centred at the bottom.
abstract final class BifrostToast {
  /// Shows [message]. A [tone] other than neutral puts its icon before it, in
  /// the colour of the text (the tone's own colour does not contrast on the
  /// inverse surface), so the shape of the icon carries the tone. With
  /// [actionLabel] the toast has an action that calls [onAction].
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
    BuildContext context,
    String message, {
    BifrostTone tone = BifrostTone.neutral,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final onInverse = BifrostColors.of(context).onInverse;
    final compact = context.bifrostWindowClass == BifrostWindowClass.compact;

    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        // The theme's behaviour too; said here so that a capped width also
        // works under a theme that is not Bifrost's (an app's widget test).
        behavior: SnackBarBehavior.floating,
        width: compact ? null : BifrostSizes.dialogMax,
        content: Row(
          children: <Widget>[
            if (tone != BifrostTone.neutral) ...<Widget>[
              ExcludeSemantics(
                child: Icon(tone.icon, size: _toastIconSize, color: onInverse),
              ),
              const SizedBox(width: BifrostSpace.s8),
            ],
            Expanded(child: Text(message)),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
  }
}
