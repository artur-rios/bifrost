import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

/// Width of one state view; no token for it.
const double _stateViewWidth = 340;

class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key, this.heldDialogs = false});

  /// Adds the dialogs that hold: a form whose notice, a refusal with a link,
  /// is pinned above its actions, and a confirmation whose barrier does not
  /// close it.
  final bool heldDialogs;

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
              if (heldDialogs) ...<Widget>[
                OutlinedButton(
                  onPressed: () => showBifrostDialogRoute<void>(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => const _NoticeForm(),
                  ),
                  child: const Text('Open form with notice'),
                ),
                OutlinedButton(
                  onPressed: () => showBifrostDialog<void>(
                    context: context,
                    title: 'Restore backup?',
                    size: BifrostDialogSize.confirmation,
                    barrierDismissible: false,
                    content: (_) => const Text(
                      'The library is replaced by the backup. '
                      'This cannot be undone.',
                    ),
                    actions: (dialogContext) => <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text('Restore'),
                      ),
                    ],
                  ),
                  child: const Text('Open held dialog'),
                ),
              ],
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

/// A tag editor that may not write its files: the fields fill the form, and
/// the refusal stays above the actions, seen without scrolling.
class _NoticeForm extends StatelessWidget {
  const _NoticeForm();

  static const List<String> _fields = <String>[
    'Title',
    'Artist',
    'Album',
    'Album artist',
    'Year',
    'Track',
    'Genre',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = BifrostColors.of(context);
    return BifrostDialogLayout(
      title: 'Edit tags',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final (i, field) in _fields.indexed) ...<Widget>[
            if (i > 0) const SizedBox(height: BifrostSpace.s16),
            TextField(decoration: InputDecoration(labelText: field)),
          ],
        ],
      ),
      notice: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.lock_outline, color: colors.muted),
          const SizedBox(width: BifrostSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('This app is not allowed to change these files.'),
                BifrostLinkButton(
                  onPressed: () {},
                  label: const Text('Open settings'),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        const FilledButton(onPressed: null, child: Text('Save')),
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
