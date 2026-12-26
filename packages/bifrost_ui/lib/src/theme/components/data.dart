import 'package:material_ui/material_ui.dart';

import '../../tokens.g.dart';
import '../bifrost_colors.dart';
import '../type_style.dart';
import 'constants.dart';

/// Height of a data table's heading row, from the mock stylesheet.
const double _headingRowHeight = 38;

/// Themes the list tiles and the data table.
ThemeData applyData(
  ThemeData base,
  BifrostColors c, {
  required double control,
  required List<String> fontFamilyFallback,
}) {
  final title = bifrostTypeStyle(
    BifrostTypeScale.title,
    c.text,
    fontFamilyFallback: fontFamilyFallback,
  );
  final small = bifrostTypeStyle(
    BifrostTypeScale.small,
    c.muted,
    fontFamilyFallback: fontFamilyFallback,
  );
  final label = bifrostTypeStyle(
    BifrostTypeScale.label,
    c.muted,
    fontFamilyFallback: fontFamilyFallback,
  );
  final body = bifrostTypeStyle(
    BifrostTypeScale.body,
    c.text,
    fontFamilyFallback: fontFamilyFallback,
  );

  return base.copyWith(
    listTileTheme: ListTileThemeData(
      titleTextStyle: title,
      subtitleTextStyle: small,
      // Material falls back to labelSmall, the tracked bold label.
      leadingAndTrailingTextStyle: small,
      iconColor: c.muted,
      // ListTile gives title and subtitle the same colour once selected, so
      // a selected tile reads in the text colour throughout.
      selectedColor: c.text,
      selectedTileColor: c.container,
      contentPadding: const EdgeInsets.symmetric(horizontal: BifrostSpace.s16),
    ),
    dataTableTheme: DataTableThemeData(
      headingRowHeight: _headingRowHeight,
      headingTextStyle: label,
      dataRowMinHeight: BifrostSizes.row,
      dataRowMaxHeight: double.infinity,
      dataTextStyle: body,
      dividerThickness: hairline,
      horizontalMargin: BifrostSpace.s16,
      // Material's 56 pushed a four-column table past a medium window.
      columnSpacing: BifrostSpace.s24,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.border)),
      ),
    ),
  );
}
