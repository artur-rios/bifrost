import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class _Item {
  const _Item(this.name, this.owner, this.status, this.tone, this.amount);

  final String name;
  final String owner;
  final String status;
  final BifrostTone tone;
  final String amount;
}

const List<_Item> _items = <_Item>[
  _Item(
    'Subscription renewal',
    'Ada Lovelace',
    'Paid',
    BifrostTone.success,
    '\$48.00',
  ),
  _Item(
    'Seat upgrade',
    'Grace Hopper',
    'Pending',
    BifrostTone.warning,
    '\$120.00',
  ),
  _Item(
    'Annual invoice',
    'Alan Turing',
    'Failed',
    BifrostTone.error,
    '\$1,240.00',
  ),
  _Item(
    'Trial extension',
    'Edsger Dijkstra',
    'Scheduled',
    BifrostTone.info,
    '\$0.00',
  ),
  _Item(
    'Refund request',
    'Barbara Liskov',
    'Draft',
    BifrostTone.neutral,
    '\$18.50',
  ),
  _Item(
    'Add-on storage',
    'Donald Knuth',
    'Paid',
    BifrostTone.success,
    '\$9.00',
  ),
];

class DataPage extends StatelessWidget {
  const DataPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = BifrostColors.of(context).muted;

    return GalleryPage(
      title: 'Data',
      subtitle: 'Lists, tables and status.',
      children: <Widget>[
        GallerySection(
          title: 'List tiles',
          child: Card(
            child: Column(
              children: <Widget>[
                for (final item in _items.take(3))
                  ListTile(
                    leading: const Icon(Icons.receipt_long_outlined),
                    title: Text(item.name),
                    subtitle: Text(item.owner),
                    trailing: Text(item.amount, style: text.bodyMedium),
                    onTap: () {},
                  ),
              ],
            ),
          ),
        ),
        GallerySection(
          title: 'Adaptive collection',
          child: BifrostAdaptiveCollection<_Item>(
            items: _items,
            onTap: (_) {},
            columns: <BifrostColumn<_Item>>[
              BifrostColumn<_Item>(
                label: 'Name',
                cell: (_, item) => Text(item.name),
              ),
              BifrostColumn<_Item>(
                label: 'Owner',
                hideInMedium: true,
                cell: (_, item) => Text(item.owner),
              ),
              BifrostColumn<_Item>(
                label: 'Status',
                cell: (_, item) =>
                    BifrostStatusPill(label: item.status, tone: item.tone),
              ),
              BifrostColumn<_Item>(
                label: 'Amount',
                numeric: true,
                cell: (_, item) => Text(item.amount),
              ),
            ],
            cardBuilder: (_, item) => Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(item.name, style: text.titleMedium),
                      Text(
                        item.owner,
                        style: text.bodySmall?.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: BifrostSpace.s12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    BifrostStatusPill(label: item.status, tone: item.tone),
                    const SizedBox(height: BifrostSpace.s4),
                    Text(item.amount, style: text.bodyMedium),
                  ],
                ),
              ],
            ),
          ),
        ),
        const GallerySection(
          title: 'Status pills',
          child: GalleryWrap(
            children: <Widget>[
              BifrostStatusPill(label: 'Neutral'),
              BifrostStatusPill(label: 'Success', tone: BifrostTone.success),
              BifrostStatusPill(label: 'Warning', tone: BifrostTone.warning),
              BifrostStatusPill(label: 'Error', tone: BifrostTone.error),
              BifrostStatusPill(label: 'Info', tone: BifrostTone.info),
            ],
          ),
        ),
      ],
    );
  }
}
