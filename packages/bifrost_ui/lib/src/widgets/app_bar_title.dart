/// How Bifrost measures an app bar's title: the page bar
/// (`bifrostPageBar`) and the full-screen form of a dialog share it. Not
/// exported: the package's own.
library;

import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// The largest text scale [AppBar] draws its title at.
const double appBarTitleMaxScale = 1.34;

/// The most lines a title that wraps takes before it ends in an ellipsis.
const int appBarTitleMaxLines = 2;

/// A painter for [text], an app bar's [Text] title, as [Text.build] draws
/// it in the default style [style] (the bar's title style): its own style
/// merged in, bold text, the accessibility text-spacing overrides (which a
/// web build takes from the page's text-spacing styles) and its text scaler,
/// by default the bar's, clamped as [AppBar] clamps it. At most [maxLines]
/// lines, the last ending in an ellipsis. Not laid out; the caller disposes
/// of it.
TextPainter appBarTitlePainter(
  BuildContext context,
  Text text,
  TextStyle style, {
  required int maxLines,
  TextWidthBasis? textWidthBasis,
  TextHeightBehavior? textHeightBehavior,
}) {
  final own = text.style;
  var effective = own == null || own.inherit ? style.merge(own) : own;
  if (MediaQuery.boldTextOf(context)) {
    effective = effective.merge(const TextStyle(fontWeight: FontWeight.bold));
  }
  final lineHeight = MediaQuery.maybeLineHeightScaleFactorOverrideOf(context);
  final letterSpacing = MediaQuery.maybeLetterSpacingOverrideOf(context);
  final wordSpacing = MediaQuery.maybeWordSpacingOverrideOf(context);
  var span = TextSpan(
    style: effective,
    text: text.data,
    locale: text.locale,
    children: text.textSpan == null ? null : <InlineSpan>[text.textSpan!],
  );
  if (lineHeight != null || letterSpacing != null || wordSpacing != null) {
    span = _withSpacingOverrides(
      TextStyle(
        height: lineHeight,
        letterSpacing: letterSpacing,
        wordSpacing: wordSpacing,
      ),
      span,
    );
  }
  // Text draws a title that has no scaler of its own but the deprecated
  // factor at that factor, past the bar's clamp.
  // ignore: deprecated_member_use
  final factor = text.textScaleFactor;

  return TextPainter(
    text: span,
    textDirection: text.textDirection ?? Directionality.of(context),
    textScaler:
        text.textScaler ??
        (factor != null
            ? TextScaler.linear(factor)
            : MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: appBarTitleMaxScale)),
    locale: text.locale ?? Localizations.maybeLocaleOf(context),
    strutStyle: text.strutStyle?.merge(StrutStyle(height: lineHeight)),
    textWidthBasis:
        text.textWidthBasis ?? textWidthBasis ?? TextWidthBasis.parent,
    textHeightBehavior:
        text.textHeightBehavior ??
        textHeightBehavior ??
        DefaultTextHeightBehavior.maybeOf(context),
    maxLines: maxLines,
    ellipsis: '…',
  );
}

/// The toolbar height a title needs: [toolbarHeight], the bar's own, unless
/// [title], laid out here [width] wide, wraps onto more than one line and
/// its lines are taller than that, as two lines are at a larger text size;
/// then theirs. A title on one line never grows the bar.
double appBarToolbarHeightFor(
  TextPainter title,
  double width,
  double toolbarHeight,
) {
  title.layout(maxWidth: max(0, width));
  final wraps = title.computeLineMetrics().length > 1;

  return wraps ? max(toolbarHeight, title.height) : toolbarHeight;
}

/// [span] with [overrides] merged into its style and into every plain
/// [TextSpan] under it, as [Text] applies the accessibility text-spacing
/// overrides of [MediaQuery] to what it draws (its private helper,
/// `_OverridingTextStyleTextSpanUtils`, in Flutter 3.50).
TextSpan _withSpacingOverrides(TextStyle overrides, TextSpan span) => TextSpan(
  text: span.text,
  children: span.children
      ?.map(
        (child) => child is TextSpan && child.runtimeType == TextSpan
            ? _withSpacingOverrides(overrides, child)
            : child,
      )
      .toList(),
  style: span.style?.merge(overrides) ?? overrides,
  locale: span.locale,
  spellOut: span.spellOut,
);
