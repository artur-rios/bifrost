import 'package:material_ui/material_ui.dart';

import '../layout/window_class.dart';
import '../tokens.g.dart';

/// How much a dialog holds: a short [confirmation] or a [form].
enum BifrostDialogSize { confirmation, form }

/// Shows a dialog that adapts to the window. From medium up it is a centred
/// [AlertDialog]. In a compact window a [BifrostDialogSize.form] is a
/// full-screen [Dialog] with a close button and the title in its app bar and
/// the [actions] at the bottom, and a [BifrostDialogSize.confirmation] is a
/// bottom sheet with the title, the content and the actions stacked full
/// width. The content scrolls when it is taller than the screen, and the
/// compact layouts keep clear of the keyboard and the bottom safe area.
///
/// Closing with the close button or by dismissing completes with null; an
/// action completes with what it passes to `Navigator.pop`.
Future<T?> showBifrostDialog<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder content,
  List<Widget> Function(BuildContext)? actions,
  BifrostDialogSize size = BifrostDialogSize.form,
}) {
  if (context.bifrostWindowClass != BifrostWindowClass.compact) {
    return showDialog<T>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        scrollable: true,
        content: content(context),
        actions: actions?.call(context),
      ),
    );
  }
  if (size == BifrostDialogSize.form) {
    return showDialog<T>(
      context: context,
      useSafeArea: false,
      builder: (context) => Dialog.fullscreen(
        child: _FullScreenForm(
          title: title,
          content: content(context),
          actions: actions?.call(context),
        ),
      ),
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _ConfirmationSheet(
      title: title,
      content: content(context),
      actions: actions?.call(context),
    ),
  );
}

class _FullScreenForm extends StatelessWidget {
  const _FullScreenForm({
    required this.title,
    required this.content,
    required this.actions,
  });

  final String title;
  final Widget content;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    // The Scaffold shrinks its body above the keyboard, so the actions at the
    // bottom of it stay in view.
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(title),
      ),
      // The safe area wraps the whole column, so that the content stops above
      // the gesture bar too when there are no actions.
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(BifrostSpace.s16),
                child: content,
              ),
            ),
            if (actions != null && actions!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(BifrostSpace.s16),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: BifrostSpace.s8,
                  runSpacing: BifrostSpace.s8,
                  children: actions!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmationSheet extends StatelessWidget {
  const _ConfirmationSheet({
    required this.title,
    required this.content,
    required this.actions,
  });

  final String title;
  final Widget content;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            BifrostSpace.s24,
            0,
            BifrostSpace.s24,
            BifrostSpace.s24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: BifrostSpace.s12),
              content,
              if (actions != null)
                for (final action in actions!) ...<Widget>[
                  const SizedBox(height: BifrostSpace.s8),
                  action,
                ],
            ],
          ),
        ),
      ),
    );
  }
}
