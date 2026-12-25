import 'package:material_ui/material_ui.dart';

import '../layout/window_class.dart';
import '../tokens.g.dart';

/// One column of the table of a [BifrostAdaptiveCollection].
class BifrostColumn<T> {
  const BifrostColumn({
    required this.label,
    required this.cell,
    this.numeric = false,
    this.hideInMedium = false,
  });

  final String label;
  final Widget Function(BuildContext, T) cell;
  final bool numeric;

  /// Drops the column from the table of a medium window.
  final bool hideInMedium;
}

/// A collection that is a table from medium up and one card per item in a
/// compact window.
///
/// It does not scroll vertically: it takes the height of its rows and expects
/// the page to scroll, so that an app can put it under a page header. A table
/// wider than the room scrolls horizontally by itself.
class BifrostAdaptiveCollection<T> extends StatelessWidget {
  const BifrostAdaptiveCollection({
    super.key,
    required this.items,
    required this.columns,
    required this.cardBuilder,
    this.onTap,
    this.windowClass,
  });

  final List<T> items;
  final List<BifrostColumn<T>> columns;

  /// The content of the card of an item, laid out inside a padded [Card].
  final Widget Function(BuildContext, T) cardBuilder;

  /// Called with the item of a tapped card or row.
  final ValueChanged<T>? onTap;

  /// Null reads the class from the width.
  final BifrostWindowClass? windowClass;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final windowClass = this.windowClass ?? context.bifrostWindowClass;

    return windowClass == BifrostWindowClass.compact
        ? _cards(context)
        : _table(context, windowClass);
  }

  Widget _cards(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: BifrostSpace.s8),
          _card(context, items[i]),
        ],
      ],
    );
  }

  Widget _card(BuildContext context, T item) {
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: BifrostSizes.minTarget),
      child: Padding(
        padding: const EdgeInsets.all(BifrostSpace.s16),
        child: cardBuilder(context, item),
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(onTap: () => onTap!(item), child: content),
    );
  }

  Widget _table(BuildContext context, BifrostWindowClass windowClass) {
    final shown = <BifrostColumn<T>>[
      for (final column in columns)
        if (!(column.hideInMedium && windowClass == BifrostWindowClass.medium))
          column,
    ];
    if (shown.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        // The table fills the width and grows past it when it must.
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: DataTable(
            showCheckboxColumn: false,
            columns: <DataColumn>[
              for (final column in shown)
                DataColumn(label: Text(column.label), numeric: column.numeric),
            ],
            rows: <DataRow>[
              for (final item in items)
                DataRow(
                  onSelectChanged: onTap == null ? null : (_) => onTap!(item),
                  cells: <DataCell>[
                    for (final column in shown)
                      DataCell(column.cell(context, item)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
