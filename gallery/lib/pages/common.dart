import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A scrollable page of the gallery: a header, then its sections.
class GalleryPage extends StatelessWidget {
  const GalleryPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.actions = const <Widget>[],
    this.pageInset = false,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final List<Widget> actions;

  /// Pads the page's sides by the page inset, where the shell's toolbar
  /// lines up: the page under an app bar.
  final bool pageInset;

  @override
  Widget build(BuildContext context) {
    final windowClass = context.bifrostWindowClass;
    final compact = windowClass == BifrostWindowClass.compact;
    final padding = compact ? BifrostSpace.s16 : BifrostSpace.s32;
    final side = pageInset ? context.bifrostPageInset : padding;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: side, vertical: padding),
      // The page's column is centred in the wide class (docs/layout.md).
      child: Align(
        alignment: windowClass == BifrostWindowClass.wide
            ? Alignment.topCenter
            : Alignment.topLeft,
        // The column is as wide as the room, up to listMax, whatever its
        // content: a narrow page keeps its content at the column's left.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: BifrostSizes.listMax),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                BifrostPageHeader(
                  title: title,
                  subtitle: subtitle,
                  actions: actions,
                ),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A titled group of a page.
class GallerySection extends StatelessWidget {
  const GallerySection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: BifrostSpace.s32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: BifrostSpace.s12),
          child,
        ],
      ),
    );
  }
}

/// Items side by side, wrapping onto the next line.
class GalleryWrap extends StatelessWidget {
  const GalleryWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: BifrostSpace.s12,
      runSpacing: BifrostSpace.s12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}

/// A small caption under or beside a demo.
class GalleryCaption extends StatelessWidget {
  const GalleryCaption(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: BifrostColors.of(context).muted),
    );
  }
}
