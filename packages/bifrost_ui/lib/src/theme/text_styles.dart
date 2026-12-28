import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';
import 'type_style.dart';

/// The entries of the type scale that Material's [TextTheme] has no slot for.
/// They carry no colour, so they take the ambient one; give a colour with
/// `copyWith` where the text needs another.
///
/// They fall back to Bifrost's own JetBrains Mono, not to the families an
/// app gives its theme (`fontFamilyFallback`): a style's own fallback
/// replaces the ambient one. Add the app's families after the style's own,
/// as given, with `copyWith`:
///
/// ```dart
/// BifrostTextStyles.mono.copyWith(
///   fontFamilyFallback: [
///     ...?BifrostTextStyles.mono.fontFamilyFallback,
///     'Noto Color Emoji',
///   ],
/// )
/// ```
abstract final class BifrostTextStyles {
  /// Code and identifiers, in the bundled JetBrains Mono.
  static final TextStyle mono = bifrostTypeStyle(
    BifrostTypeScale.mono,
    null,
    family: BifrostFonts.mono,
  );

  /// Body text with weight, as in navigation and emphasis.
  static final TextStyle bodyStrong = bifrostTypeStyle(
    BifrostTypeScale.bodyStrong,
    null,
  );
}
