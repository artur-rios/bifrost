import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

/// Width of one state view; no token for it.
const double _stateViewWidth = 340;

class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'Feedback',
      subtitle: 'Toasts, dialogs, state views and progress.',
      children: <Widget>[
        GallerySection(
          title: 'Toast and dialog',
          child: GalleryWrap(
            children: <Widget>[
              OutlinedButton(
                onPressed: () => BifrostToast.show(
                  context,
                  'Changes saved',
                  tone: BifrostTone.success,
                  actionLabel: 'Undo',
                ),
                child: const Text('Show toast'),
              ),
              FilledButton(
                onPressed: () => showBifrostDialog<void>(
                  context: context,
                  title: 'Delete item?',
                  size: BifrostDialogSize.confirmation,
                  content: (_) => const Text('This cannot be undone.'),
                  actions: (dialogContext) => <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
                child: const Text('Open dialog'),
              ),
              OutlinedButton(
                onPressed: () => showBifrostDialog<void>(
                  context: context,
                  title: 'Edit item',
                  content: (_) => const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextField(decoration: InputDecoration(labelText: 'Name')),
                      SizedBox(height: BifrostSpace.s16),
                      TextField(
                        decoration: InputDecoration(labelText: 'Description'),
                      ),
                    ],
                  ),
                  actions: (dialogContext) => <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Save'),
                    ),
                  ],
                ),
                child: const Text('Open form'),
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'State views',
          child: Wrap(
            spacing: BifrostSpace.s16,
            runSpacing: BifrostSpace.s16,
            children: <Widget>[
              _Framed(
                child: BifrostEmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'Nothing here yet',
                  message: 'Create your first item to get started.',
                  action: FilledButton(
                    onPressed: () {},
                    child: const Text('New item'),
                  ),
                ),
              ),
              const _Framed(child: BifrostLoadingState(label: 'Loading items')),
              _Framed(
                child: BifrostErrorState(
                  title: 'Could not load items',
                  message: 'Check your connection and try again.',
                  onRetry: () {},
                ),
              ),
            ],
          ),
        ),
        const GallerySection(
          title: 'Progress',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: BifrostSizes.formMax,
                child: LinearProgressIndicator(value: 0.6),
              ),
              SizedBox(height: BifrostSpace.s16),
              GalleryWrap(
                children: <Widget>[
                  CircularProgressIndicator(value: 0.6),
                  CircularProgressIndicator(),
                ],
              ),
              SizedBox(height: BifrostSpace.s16),
              // On a card, which is raised: the track keeps showing.
              SizedBox(
                width: BifrostSizes.formMax,
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(BifrostSpace.s16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Storage used'),
                        SizedBox(height: BifrostSpace.s12),
                        LinearProgressIndicator(value: 0.6),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A state view at the width it would have in a column of a page.
class _Framed extends StatelessWidget {
  const _Framed({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: _stateViewWidth, child: child);
  }
}
