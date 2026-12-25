import 'package:material_ui/material_ui.dart';

import '../theme/bifrost_colors.dart';

/// The meaning a pill or a toast carries. It is always paired with an icon, so
/// that colour is never the only signal.
enum BifrostTone { neutral, success, warning, error, info }

/// How a [BifrostTone] looks: the colour and the default icon that the status
/// pill and the toast share.
extension BifrostToneStyle on BifrostTone {
  /// The colour of the tone in the theme of [colors]. Neutral is the text
  /// colour.
  Color colorIn(BifrostColors colors) {
    switch (this) {
      case BifrostTone.neutral:
        return colors.text;
      case BifrostTone.success:
        return colors.success;
      case BifrostTone.warning:
        return colors.warning;
      case BifrostTone.error:
        return colors.error;
      case BifrostTone.info:
        return colors.info;
    }
  }

  /// The icon the tone shows when the caller gives none.
  IconData get icon {
    switch (this) {
      case BifrostTone.neutral:
        return Icons.circle_outlined;
      case BifrostTone.success:
        return Icons.check_circle_outline;
      case BifrostTone.warning:
        return Icons.warning_amber;
      case BifrostTone.error:
        return Icons.error_outline;
      case BifrostTone.info:
        return Icons.info_outline;
    }
  }
}
