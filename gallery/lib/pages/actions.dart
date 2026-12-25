import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class ActionsPage extends StatefulWidget {
  const ActionsPage({super.key, this.focusNode});

  /// Focuses the first button, to show the focus ring.
  final FocusNode? focusNode;

  @override
  State<ActionsPage> createState() => _ActionsPageState();
}

class _ActionsPageState extends State<ActionsPage> {
  String _view = 'list';
  final Set<String> _filters = <String>{'Active'};

  @override
  Widget build(BuildContext context) {
    void noop() {}

    return GalleryPage(
      title: 'Actions',
      subtitle: 'Buttons, segmented controls and chips.',
      actions: <Widget>[
        MenuAnchor(
          menuChildren: <Widget>[
            MenuItemButton(onPressed: noop, child: const Text('CSV')),
            MenuItemButton(onPressed: noop, child: const Text('Excel')),
            MenuItemButton(onPressed: noop, child: const Text('PDF')),
          ],
          builder: (context, menu, _) => OutlinedButton(
            onPressed: () => menu.isOpen ? menu.close() : menu.open(),
            child: const Text('Export'),
          ),
        ),
        FilledButton(onPressed: noop, child: const Text('New item')),
      ],
      children: <Widget>[
        GallerySection(
          title: 'Buttons',
          child: GalleryWrap(
            children: <Widget>[
              FilledButton(onPressed: noop, child: const Text('Filled')),
              FilledButton.tonal(onPressed: noop, child: const Text('Tonal')),
              OutlinedButton(onPressed: noop, child: const Text('Outlined')),
              TextButton(onPressed: noop, child: const Text('Text')),
              FilledButton.icon(
                onPressed: noop,
                icon: const Icon(Icons.add),
                label: const Text('With icon'),
              ),
              IconButton(
                onPressed: noop,
                icon: const Icon(Icons.favorite_border),
                tooltip: 'Favourite',
              ),
              IconButton.filled(
                onPressed: noop,
                icon: const Icon(Icons.edit),
                tooltip: 'Edit',
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'Link',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Links have no edge of their own: a wider gap than the other
              // buttons' keeps two of them from reading as one phrase.
              Wrap(
                spacing: BifrostSpace.s24,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  BifrostLinkButton(
                    onPressed: noop,
                    label: const Text('Change details'),
                  ),
                  BifrostLinkButton(
                    onPressed: noop,
                    icon: const Icon(Icons.add),
                    label: const Text('Add a member'),
                  ),
                  const BifrostLinkButton(
                    onPressed: null,
                    label: Text('Disabled'),
                  ),
                ],
              ),
              const SizedBox(height: BifrostSpace.s16),
              // On a keyline: the heading, the text and the actions start at
              // the same edge.
              Text('Billing', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: BifrostSpace.s4),
              const Text('Paid monthly by card. The next invoice is on 1 May.'),
              Wrap(
                spacing: BifrostSpace.s24,
                children: <Widget>[
                  BifrostLinkButton(
                    onPressed: noop,
                    label: const Text('Change plan'),
                  ),
                  BifrostLinkButton(
                    onPressed: noop,
                    label: const Text('View invoices'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const GallerySection(
          title: 'Disabled',
          child: GalleryWrap(
            children: <Widget>[
              FilledButton(onPressed: null, child: Text('Filled')),
              FilledButton.tonal(onPressed: null, child: Text('Tonal')),
              OutlinedButton(onPressed: null, child: Text('Outlined')),
              TextButton(onPressed: null, child: Text('Text')),
              IconButton(onPressed: null, icon: Icon(Icons.favorite_border)),
            ],
          ),
        ),
        GallerySection(
          title: 'Focused',
          child: GalleryWrap(
            children: <Widget>[
              FilledButton(
                focusNode: widget.focusNode,
                onPressed: noop,
                child: const Text('Focused'),
              ),
              OutlinedButton(onPressed: noop, child: const Text('Next')),
            ],
          ),
        ),
        GallerySection(
          title: 'Segmented control',
          child: SegmentedButton<String>(
            segments: const <ButtonSegment<String>>[
              ButtonSegment<String>(
                value: 'list',
                icon: Icon(Icons.view_list),
                label: Text('List'),
              ),
              ButtonSegment<String>(
                value: 'grid',
                icon: Icon(Icons.grid_view),
                label: Text('Grid'),
              ),
              ButtonSegment<String>(
                value: 'map',
                icon: Icon(Icons.map_outlined),
                label: Text('Map'),
              ),
            ],
            selected: <String>{_view},
            onSelectionChanged: (value) => setState(() => _view = value.first),
          ),
        ),
        GallerySection(
          title: 'Chips',
          child: GalleryWrap(
            children: <Widget>[
              for (final label in const <String>['Active', 'Paused', 'Draft'])
                FilterChip(
                  label: Text(label),
                  selected: _filters.contains(label),
                  onSelected: (on) => setState(
                    () => on ? _filters.add(label) : _filters.remove(label),
                  ),
                ),
              ChoiceChip(
                label: const Text('Choice'),
                selected: true,
                onSelected: (_) {},
              ),
              InputChip(label: const Text('Input'), onDeleted: noop),
              const ActionChip(label: Text('Disabled'), onPressed: null),
            ],
          ),
        ),
        GallerySection(
          title: 'On a card',
          // The fills that sit on a card (a tonal button, a neutral pill)
          // are a step past its tone.
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(BifrostSpace.s16),
              child: GalleryWrap(
                children: <Widget>[
                  const BifrostStatusPill(label: 'Owner'),
                  FilledButton.tonal(
                    onPressed: noop,
                    child: const Text('Manage payment'),
                  ),
                  OutlinedButton(onPressed: noop, child: const Text('Cancel')),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
