import 'package:material_ui/material_ui.dart';

import '../../tokens.g.dart';
import '../bifrost_colors.dart';
import '../type_style.dart';

/// Height of a data table's heading row, from the mock stylesheet.
const double _headingRowHeight = 38;

/// Themes the list tiles and the data table.
ThemeData applyData(
  ThemeData base,
  BifrostColors c, {
  required double control,
}) {
  final title = bifrostTypeStyle(BifrostTypeScale.title, c.text);
  final small = bifrostTypeStyle(BifrostTypeScale.small, c.muted);
  final label = bifrostTypeStyle(BifrostTypeScale.label, c.muted);
  final body = bifrostTypeStyle(BifrostTypeScale.body, c.text);

  return base.copyWith(
    listTileTheme: ListTileThemeData(
      titleTextStyle: title,
      subtitleTextStyle: small,
      iconColor: c.muted,
      textColor: c.text,
      selectedColor: c.text,
      selectedTileColor: c.raised,
      minTileHeight: BifrostSizes.row,
      contentPadding: const EdgeInsets.symmetric(horizontal: BifrostSpace.s16),
    ),
    dataTableTheme: DataTableThemeData(
      headingRowHeight: _headingRowHeight,
      headingTextStyle: label,
      dataRowMinHeight: BifrostSizes.row,
      dataRowMaxHeight: double.infinity,
      dataTextStyle: body,
      dividerThickness: 1,
      horizontalMargin: BifrostSpace.s16,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.border)),
      ),
    ),
  );
}
