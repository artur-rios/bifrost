import 'dart:math';

import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        RenderBoxContainerDefaultsMixin;
import 'package:material_ui/material_ui.dart';

import '../layout/window_class.dart';
import '../tokens.g.dart';

/// The largest text scale [AppBar] draws its title at.
const double _appBarTitleMaxScale = 1.34;

/// The most lines a full-screen form's title takes before it ends in an
/// ellipsis.
const int _formTitleMaxLines = 2;

/// The largest share of the window's height a dialog's notice takes; a
/// taller notice scrolls within it.
const double _noticeMaxShare = 1 / 3;

/// How much a dialog holds: a short [confirmation] or a [form].
enum BifrostDialogSize { confirmation, form }

/// The route a [showBifrostDialogRoute] opened, its size and whether it
/// holds against its barrier, for the layout built inside it.
class _DialogRouteScope extends InheritedWidget {
  const _DialogRouteScope({
    required this.size,
    required this.barrierDismissible,
    required super.child,
  });

  final BifrostDialogSize size;

  /// False when the barrier and the sheet's drag do not close the route: the
  /// sheet then has no drag handle above its title.
  final bool barrierDismissible;

  static _DialogRouteScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DialogRouteScope>();

  @override
  bool updateShouldNotify(_DialogRouteScope oldWidget) =>
      size != oldWidget.size ||
      barrierDismissible != oldWidget.barrierDismissible;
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
///
/// [barrierDismissible] false keeps a tap outside a centred dialog, and a tap
/// on the barrier or a drag down of a compact confirmation's sheet (which
/// then shows no drag handle), from closing it. The full-screen form has no
/// barrier. A form that must not close while it works pairs it with a
/// [PopScope] whose `canPop` is false, for the system's back, and with
/// [BifrostDialogLayout.canClose] false.
Future<T?> showBifrostDialogRoute<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  BifrostDialogSize size = BifrostDialogSize.form,
  bool useRootNavigator = true,
  bool barrierDismissible = true,
}) {
  final windowClass = context.bifrostWindowClass;
  Widget scoped(BuildContext context) => BifrostWindowClassScope(
    windowClass: windowClass,
    child: _DialogRouteScope(
      size: size,
      barrierDismissible: barrierDismissible,
      child: Builder(builder: builder),
    ),
  );

  if (windowClass != BifrostWindowClass.compact) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      useRootNavigator: useRootNavigator,
      builder: scoped,
    );
  }
  if (size == BifrostDialogSize.form) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      useSafeArea: false,
      useRootNavigator: useRootNavigator,
      builder: scoped,
    );
  }

  // A sheet taller than the window takes its whole height: without the safe
  // area its handle and title would go under the status bar. A sheet that
  // cannot be dragged away shows no drag handle: the handle follows
  // enableDrag.
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: barrierDismissible,
    enableDrag: barrierDismissible,
    useRootNavigator: useRootNavigator,
    builder: scoped,
  );
}

/// Shows a dialog that adapts to the window: [showBifrostDialogRoute] with a
/// [BifrostDialogLayout] of [title], [content] and [actions]. The route opens
/// on the root navigator unless [useRootNavigator] is false, as
/// [showDialog]'s does. [barrierDismissible] false keeps a tap on the
/// barrier, or a drag of the compact sheet, from closing it, as in
/// [showBifrostDialogRoute].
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
  bool barrierDismissible = true,
}) {
  return showBifrostDialogRoute<T>(
    context: context,
    size: size,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    builder: (context) => BifrostDialogLayout(
      title: title,
      content: content(context),
      actions: actions?.call(context),
      size: size,
    ),
  );
}

/// What a dialog shows, laid out for its window class. From medium up it is
/// a centred [AlertDialog], its [actions] in one row at the end when they fit
/// and full width, one under another, the last lowest, when they do not. In
/// a compact window a [BifrostDialogSize.form] is a full-screen [Dialog] with
/// a close button and the title in its app bar and the [actions] at the
/// bottom, full width, the last (the primary) lowest;
/// a [BifrostDialogSize.confirmation] is the body of a bottom sheet with the
/// title, the content and the actions stacked full width. The content scrolls
/// when it is taller than the screen, and the compact layouts keep clear of
/// the keyboard and the bottom safe area.
///
/// Inside a [showBifrostDialogRoute] the route's size wins over [size], since
/// the route already has that form. [windowClass] null reads the class from
/// the context: the route's scope, which is the caller's.
///
/// [notice] is a part pinned between the scrolling content and the actions,
/// in all three forms, for a line that must be seen without scrolling (a
/// refusal, a progress line). It is read after the content and before the
/// actions. It takes at most a third of the window's height; a taller notice
/// scrolls within that, by itself. Null draws as before.
///
/// The full-screen form's close button asks the route, as the system's back
/// does (`Navigator.maybePop`): a [PopScope] above the layout has its say,
/// and its `onPopInvokedWithResult` runs. [canClose] false disables that
/// button, which is announced as disabled and keeps its tooltip: the route
/// tells no one when a scope's `canPop` changes, so the app says it here
/// (`canClose: !busy`, with `PopScope(canPop: !busy)`). It has no effect on
/// the centred dialog and the sheet, which have no close button: there the
/// app pairs `PopScope(canPop: false)` with `barrierDismissible: false` on
/// the route.
class BifrostDialogLayout extends StatelessWidget {
  const BifrostDialogLayout({
    super.key,
    required this.title,
    required this.content,
    this.actions,
    this.size = BifrostDialogSize.form,
    this.windowClass,
    this.notice,
    this.canClose = true,
  });

  final String title;
  final Widget content;
  final List<Widget>? actions;
  final BifrostDialogSize size;
  final BifrostWindowClass? windowClass;

  /// A line pinned above the actions, seen without scrolling.
  final Widget? notice;

  /// False disables the full-screen form's close button.
  final bool canClose;

  @override
  Widget build(BuildContext context) {
    final windowClass = this.windowClass ?? context.bifrostWindowClass;
    final route = _DialogRouteScope.maybeOf(context);
    final size = route?.size ?? this.size;
    final notice = this.notice;

    if (windowClass != BifrostWindowClass.compact) {
      final actions = this.actions;
      final row = actions == null || actions.isEmpty
          ? null
          : _DialogActions(children: actions);
      return AlertDialog(
        title: Text(title),
        scrollable: true,
        content: content,
        // AlertDialog's own bar holds the one widget, which takes its whole
        // width: the padding around the actions stays the dialog's. A notice
        // stands above the row there, pinned under the scrolling content at
        // its keyline, and the row's stacking rule applies to the actions
        // alone.
        actions: notice == null
            ? (row == null ? actions : <Widget>[row])
            : <Widget>[
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    DefaultTextStyle.merge(
                      style: DialogTheme.of(context).contentTextStyle,
                      child: _Notice(child: notice),
                    ),
                    if (row != null) ...<Widget>[
                      const SizedBox(height: BifrostSpace.s16),
                      row,
                    ],
                  ],
                ),
              ],
      );
    }
    if (size == BifrostDialogSize.form) {
      return Dialog.fullscreen(
        child: _FullScreenForm(
          title: title,
          content: content,
          notice: notice,
          actions: actions,
          canClose: canClose,
        ),
      );
    }

    // A sheet that cannot be dragged shows no handle, whose band would
    // have held the title clear of the rounded top edge.
    final sheetTitle = _SheetTitle(
      title: title,
      belowHandle: route?.barrierDismissible ?? true,
    );
    if (notice == null) {
      return _ConfirmationSheet(
        title: sheetTitle,
        content: content,
        actions: actions,
      );
    }
    return _ConfirmationSheetWithNotice(
      title: sheetTitle,
      content: content,
      notice: notice,
      actions: actions,
    );
  }
}

/// A dialog's notice: as tall as it is, up to a share of the window's height
/// past which it scrolls by itself, so that the content and the actions keep
/// the rest.
class _Notice extends StatelessWidget {
  const _Notice({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * _noticeMaxShare,
      ),
      // Not the route's primary scroll view: the content's is.
      child: SingleChildScrollView(primary: false, child: child),
    );
  }
}

class _FullScreenForm extends StatelessWidget {
  const _FullScreenForm({
    required this.title,
    required this.content,
    required this.notice,
    required this.actions,
    required this.canClose,
  });

  final String title;
  final Widget content;
  final Widget? notice;
  final List<Widget>? actions;
  final bool canClose;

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
            // As the system's back: a PopScope above the layout decides.
            onPressed: canClose ? () => Navigator.maybePop(context) : null,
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
              // Pinned under the content: the content's padding above it,
              // the actions' below.
              if (notice != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    BifrostSpace.s16,
                    0,
                    BifrostSpace.s16,
                    actions == null || actions!.isEmpty ? BifrostSpace.s16 : 0,
                  ),
                  child: _Notice(child: notice!),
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

/// A compact sheet's title. Under the drag handle it starts at the sheet's
/// top, the handle's 48 px band above it; with no handle it keeps
/// [BifrostSpace.s24] from the rounded top edge, the inset the sheet keeps on
/// its sides and bottom and a centred dialog keeps above its title.
class _SheetTitle extends StatelessWidget {
  const _SheetTitle({required this.title, required this.belowHandle});

  final String title;
  final bool belowHandle;

  @override
  Widget build(BuildContext context) {
    final text = Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
    if (belowHandle) return text;
    return Padding(
      padding: const EdgeInsets.only(top: BifrostSpace.s24),
      child: text,
    );
  }
}

class _ConfirmationSheet extends StatelessWidget {
  const _ConfirmationSheet({
    required this.title,
    required this.content,
    required this.actions,
  });

  final Widget title;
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
              title,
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

/// A compact confirmation with a notice: the title and the content scroll,
/// and the notice and the actions under them stay in the sheet.
class _ConfirmationSheetWithNotice extends StatelessWidget {
  const _ConfirmationSheetWithNotice({
    required this.title,
    required this.content,
    required this.notice,
    required this.actions,
  });

  final Widget title;
  final Widget content;
  final Widget notice;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final actions = this.actions ?? const <Widget>[];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: BifrostSpace.s24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    title,
                    const SizedBox(height: BifrostSpace.s12),
                    content,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                BifrostSpace.s24,
                BifrostSpace.s16,
                BifrostSpace.s24,
                BifrostSpace.s24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _Notice(child: notice),
                  for (final action in actions) ...<Widget>[
                    const SizedBox(height: BifrostSpace.s8),
                    action,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The space [AlertDialog] puts between its actions in a row: half the 16 of
/// its default button padding, which a [BifrostDialogLayout] never sets.
const double _alertDialogActionSpacing = 16 / 2;

/// A centred dialog's actions. When they fit one row they stand in it at the
/// end, as [AlertDialog]'s [OverflowBar] puts them; when they do not, they
/// stack full width, one under another, in their order, the last (the
/// primary) lowest, as the compact sheet stacks them.
///
/// They fit by [OverflowBar]'s own measure, so the row holds exactly where
/// Material's held: each action at its own width, plus the spacing between
/// them, against the width the dialog gives its actions. Each action is
/// built once, in either arrangement.
class _DialogActions extends MultiChildRenderObjectWidget {
  const _DialogActions({required super.children});

  @override
  _RenderDialogActions createRenderObject(BuildContext context) =>
      _RenderDialogActions(textDirection: Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderDialogActions renderObject,
  ) {
    renderObject.textDirection = Directionality.of(context);
  }
}

class _DialogActionsParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderDialogActions extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _DialogActionsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _DialogActionsParentData> {
  _RenderDialogActions({required this._textDirection});

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _DialogActionsParentData) {
      child.parentData = _DialogActionsParentData();
    }
  }

  /// The row's width for actions [widths] wide, summed as [OverflowBar]
  /// sums them.
  double _rowWidth(Iterable<double> widths) =>
      widths.fold(0.0, (sum, width) => sum + width) +
      _alertDialogActionSpacing * (childCount - 1);

  /// What a stacked action is given: the whole width.
  BoxConstraints _stacked(BoxConstraints constraints) =>
      constraints.loosen().tighten(width: constraints.maxWidth);

  double _intrinsicHeight(
    double width,
    double Function(RenderBox child, double width) height,
  ) {
    final children = getChildrenAsList();
    if (children.isEmpty) return 0;
    final rowWidth = _rowWidth(
      children.map((child) => child.getMinIntrinsicWidth(double.infinity)),
    );
    final heights = children.map((child) => height(child, width));
    if (rowWidth > width) {
      return heights.fold(0.0, (sum, h) => sum + h) +
          BifrostSpace.s8 * (children.length - 1);
    }
    return heights.reduce(max);
  }

  @override
  double computeMinIntrinsicWidth(double height) => childCount == 0
      ? 0
      : _rowWidth(
          getChildrenAsList().map(
            (child) => child.getMinIntrinsicWidth(double.infinity),
          ),
        );

  @override
  double computeMaxIntrinsicWidth(double height) => childCount == 0
      ? 0
      : _rowWidth(
          getChildrenAsList().map(
            (child) => child.getMaxIntrinsicWidth(double.infinity),
          ),
        );

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight(
    width,
    (child, width) => child.getMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight(
    width,
    (child, width) => child.getMaxIntrinsicHeight(width),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final children = getChildrenAsList();
    if (children.isEmpty) return constraints.smallest;
    final loose = constraints.loosen();
    final sizes = [for (final child in children) child.getDryLayout(loose)];
    if (_rowWidth(sizes.map((size) => size.width)) > constraints.maxWidth) {
      final stacked = _stacked(constraints);
      var height = -BifrostSpace.s8;
      for (final child in children) {
        height += child.getDryLayout(stacked).height + BifrostSpace.s8;
      }
      return constraints.constrain(Size(constraints.maxWidth, height));
    }
    return constraints.constrain(
      Size(constraints.maxWidth, sizes.map((size) => size.height).reduce(max)),
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final children = getChildrenAsList();
    if (children.isEmpty) return null;
    final loose = constraints.loosen();
    final sizes = [for (final child in children) child.getDryLayout(loose)];
    if (_rowWidth(sizes.map((size) => size.width)) > constraints.maxWidth) {
      return children.first.getDryBaseline(_stacked(constraints), baseline);
    }
    final height = sizes.map((size) => size.height).reduce(max);
    double? highest;
    for (final (i, child) in children.indexed) {
      final distance = child.getDryBaseline(loose, baseline);
      if (distance == null) continue;
      final shifted = distance + (height - sizes[i].height) / 2;
      highest = highest == null ? shifted : min(highest, shifted);
    }
    return highest;
  }

  @override
  void performLayout() {
    final children = getChildrenAsList();
    if (children.isEmpty) {
      size = constraints.smallest;
      return;
    }

    // Each action at its own width first, as OverflowBar measures them.
    final loose = constraints.loosen();
    for (final child in children) {
      child.layout(loose, parentUsesSize: true);
    }
    final rowWidth = _rowWidth(children.map((child) => child.size.width));

    if (rowWidth > constraints.maxWidth) {
      final stacked = _stacked(constraints);
      var y = 0.0;
      for (final child in children) {
        child.layout(stacked, parentUsesSize: true);
        (child.parentData! as _DialogActionsParentData).offset = Offset(0, y);
        y += child.size.height + BifrostSpace.s8;
      }
      size = constraints.constrain(
        Size(constraints.maxWidth, y - BifrostSpace.s8),
      );
      return;
    }

    // At the end, centred on the row's height: OverflowBar's row with
    // AlertDialog's end alignment, which is the left in a right-to-left
    // dialog.
    final height = children.map((child) => child.size.height).reduce(max);
    size = constraints.constrain(Size(constraints.maxWidth, height));
    final rtl = textDirection == TextDirection.rtl;
    var x = rtl ? rowWidth - children.first.size.width : size.width - rowWidth;
    for (final (i, child) in children.indexed) {
      (child.parentData! as _DialogActionsParentData).offset = Offset(
        x,
        (height - child.size.height) / 2,
      );
      if (!rtl) {
        x += child.size.width + _alertDialogActionSpacing;
      } else if (i + 1 < children.length) {
        x -= children[i + 1].size.width + _alertDialogActionSpacing;
      }
    }
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
