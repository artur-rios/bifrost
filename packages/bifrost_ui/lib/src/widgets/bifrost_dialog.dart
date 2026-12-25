import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../layout/window_class.dart';
import '../tokens.g.dart';

/// The largest text scale [AppBar] draws its title at.
const double _appBarTitleMaxScale = 1.34;

/// The most lines a full-screen form's title takes before it ends in an
/// ellipsis.
const int _formTitleMaxLines = 2;

/// How much a dialog holds: a short [confirmation] or a [form].
enum BifrostDialogSize { confirmation, form }

/// The route a [showBifrostDialogRoute] opened, and its size, for the layout
/// built inside it.
class _DialogRouteScope extends InheritedWidget {
  const _DialogRouteScope({required this.size, required super.child});

  final BifrostDialogSize size;

  static BifrostDialogSize? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DialogRouteScope>()?.size;

  @override
  bool updateShouldNotify(_DialogRouteScope oldWidget) =>
      size != oldWidget.size;
}

/// Opens the route a dialog of [size] takes in the caller's window class: a
/// dialog from medium up; in a compact window a full-screen route for a
/// [BifrostDialogSize.form] and a modal bottom sheet for a
/// [BifrostDialogSize.confirmation].
///
/// The class is read from [context], the caller's: the route itself is built
/// outside the [BifrostWindowClassScope] of a shell, so [builder] runs inside
/// a scope of the caller's class. [builder] returns a [BifrostDialogLayout],
/// usually from the app's own stateful widget, so that its actions can follow
/// its content (a Save that waits for a valid form, a confirm that waits for
/// a typed word).
///
/// Every route opens on the root navigator, as [showDialog]'s do, so that
/// it covers a shell with a navigator of its own, its bottom bar included.
/// [useRootNavigator] is [showDialog]'s own parameter of that name: false
/// opens the route on the navigator nearest [context]. The bottom sheet keeps
/// clear of the status bar however tall its content.
///
/// Closing with the close button or by dismissing completes with null; an
/// action completes with what it passes to `Navigator.pop`.
Future<T?> showBifrostDialogRoute<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  BifrostDialogSize size = BifrostDialogSize.form,
  bool useRootNavigator = true,
}) {
  final windowClass = context.bifrostWindowClass;
  Widget scoped(BuildContext context) => BifrostWindowClassScope(
    windowClass: windowClass,
    child: _DialogRouteScope(
      size: size,
      child: Builder(builder: builder),
    ),
  );

  if (windowClass != BifrostWindowClass.compact) {
    return showDialog<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      builder: scoped,
    );
  }
  if (size == BifrostDialogSize.form) {
    return showDialog<T>(
      context: context,
      useSafeArea: false,
      useRootNavigator: useRootNavigator,
      builder: scoped,
    );
  }

  // A sheet taller than the window takes its whole height: without the safe
  // area its handle and title would go under the status bar.
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: useRootNavigator,
    builder: scoped,
  );
}

/// Shows a dialog that adapts to the window: [showBifrostDialogRoute] with a
/// [BifrostDialogLayout] of [title], [content] and [actions]. The route opens
/// on the root navigator unless [useRootNavigator] is false, as
/// [showDialog]'s does.
///
/// Closing with the close button or by dismissing completes with null; an
/// action completes with what it passes to `Navigator.pop`.
Future<T?> showBifrostDialog<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder content,
  List<Widget> Function(BuildContext)? actions,
  BifrostDialogSize size = BifrostDialogSize.form,
  bool useRootNavigator = true,
}) {
  return showBifrostDialogRoute<T>(
    context: context,
    size: size,
    useRootNavigator: useRootNavigator,
    builder: (context) => BifrostDialogLayout(
      title: title,
      content: content(context),
      actions: actions?.call(context),
      size: size,
    ),
  );
}

/// What a dialog shows, laid out for its window class. From medium up it is
/// a centred [AlertDialog]. In a compact window a [BifrostDialogSize.form] is
/// a full-screen [Dialog] with a close button and the title in its app bar
/// and the [actions] at the bottom, full width, the last (the primary) lowest;
/// a [BifrostDialogSize.confirmation] is the body of a bottom sheet with the
/// title, the content and the actions stacked full width. The content scrolls
/// when it is taller than the screen, and the compact layouts keep clear of
/// the keyboard and the bottom safe area.
///
/// Inside a [showBifrostDialogRoute] the route's size wins over [size], since
/// the route already has that form. [windowClass] null reads the class from
/// the context: the route's scope, which is the caller's.
class BifrostDialogLayout extends StatelessWidget {
  const BifrostDialogLayout({
    super.key,
    required this.title,
    required this.content,
    this.actions,
    this.size = BifrostDialogSize.form,
    this.windowClass,
  });

  final String title;
  final Widget content;
  final List<Widget>? actions;
  final BifrostDialogSize size;
  final BifrostWindowClass? windowClass;

  @override
  Widget build(BuildContext context) {
    final windowClass = this.windowClass ?? context.bifrostWindowClass;
    final size = _DialogRouteScope.maybeOf(context) ?? this.size;

    if (windowClass != BifrostWindowClass.compact) {
      return AlertDialog(
        title: Text(title),
        scrollable: true,
        content: content,
        actions: actions,
      );
    }
    if (size == BifrostDialogSize.form) {
      return Dialog.fullscreen(
        child: _FullScreenForm(
          title: title,
          content: content,
          actions: actions,
        ),
      );
    }

    return _ConfirmationSheet(title: title, content: content, actions: actions);
  }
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

  /// The toolbar's height for a bar [width] wide: the theme's, which holds
  /// two lines of the title at the normal text size, or the title's own
  /// when a larger text size wraps it taller than that. A one-line title
  /// never grows the bar.
  double _toolbarHeight(BuildContext context, double width) {
    final bar = AppBarTheme.of(context);
    final height = bar.toolbarHeight ?? kToolbarHeight;
    // The width AppBar gives its title: the bar less its side safe area,
    // the close button's box and the spacing on both sides of the title.
    final spacing = bar.titleSpacing ?? NavigationToolbar.kMiddleSpacing;
    final titleWidth =
        width -
        MediaQuery.paddingOf(context).horizontal -
        (bar.leadingWidth ?? kToolbarHeight) -
        2 * spacing;
    final painter = TextPainter(
      text: TextSpan(
        text: title,
        style: bar.titleTextStyle ?? Theme.of(context).textTheme.titleLarge,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: _appBarTitleMaxScale),
      maxLines: _formTitleMaxLines,
      ellipsis: '\u2026',
    )..layout(maxWidth: max(0, titleWidth));
    final titleHeight = painter.height;
    painter.dispose();

    return max(height, titleHeight);
  }

  @override
  Widget build(BuildContext context) {
    // The Scaffold shrinks its body above the keyboard, so the actions at the
    // bottom of it stay in view.
    return LayoutBuilder(
      builder: (context, constraints) => Scaffold(
        appBar: AppBar(
          toolbarHeight: _toolbarHeight(context, constraints.maxWidth),
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.of(context).pop(),
          ),
          // A title too long for one line wraps onto a second before it is
          // cut, as Fortuna's "New recurring commitment" does at 360 px.
          title: Text(
            title,
            maxLines: _formTitleMaxLines,
            softWrap: true,
            overflow: TextOverflow.ellipsis,
          ),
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
              // Full width, one under another, in their order: the primary
              // action comes last, lowest, nearest the thumb.
              if (actions != null && actions!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(BifrostSpace.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (var i = 0; i < actions!.length; i++) ...<Widget>[
                        if (i > 0) const SizedBox(height: BifrostSpace.s8),
                        actions![i],
                      ],
                    ],
                  ),
                ),
            ],
          ),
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
