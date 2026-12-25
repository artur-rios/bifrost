import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

final String _gap = BifrostSizes.panelGap.round().toString();
final String _radius = BifrostRadius.card.round().toString();

class ShellPage extends StatelessWidget {
  const ShellPage({super.key, this.themeMode = ThemeMode.system});

  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    final windowClass = context.bifrostWindowClass;
    final text = Theme.of(context).textTheme;

    return GalleryPage(
      title: 'Page header',
      subtitle: 'Under the toolbar: the window, its panels and this header.',
      // The page under the app's toolbar starts at the page inset, where the
      // toolbar's leading icon does.
      pageInset: true,
      actions: <Widget>[
        OutlinedButton(onPressed: () {}, child: const Text('Secondary')),
        FilledButton(onPressed: () {}, child: const Text('Primary')),
      ],
      children: <Widget>[
        GallerySection(
          title: 'Window class',
          child: Text(
            'This window is ${windowClass.name}: '
            '${windowClass == BifrostWindowClass.compact ? 'edge to edge with a bottom bar' : 'floating panels on the ground, $_gap px apart'}.',
            style: text.bodyMedium,
          ),
        ),
        GallerySection(
          title: 'Theme mode',
          child: BifrostThemeModeControl(value: themeMode, onChanged: (_) {}),
        ),
        GallerySection(
          title: 'Panel',
          child: ColoredBox(
            color: BifrostColors.of(context).ground,
            child: Padding(
              padding: const EdgeInsets.all(BifrostSizes.panelGap),
              child: BifrostPanel(
                child: Padding(
                  padding: const EdgeInsets.all(BifrostSpace.s16),
                  child: Text(
                    'A floating panel on the ground: the background colour, '
                    'radius $_radius, $_gap px around it.',
                    style: text.bodyMedium,
                  ),
                ),
              ),
            ),
          ),
        ),
        GallerySection(
          title: 'Card',
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(BifrostSpace.s16),
              child: Text(
                'A flat card: radius $_radius and no shadow.',
                style: text.bodyMedium,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A bar the shell keeps under the page at every window size, as a music
/// player keeps its playback bar: a title and three icon buttons. Its
/// height is its own, and the shell's surface is behind it.
class ShellFooter extends StatelessWidget {
  const ShellFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      // The title starts at the page inset of the shell's window class.
      padding: EdgeInsetsDirectional.only(
        start: context.bifrostPageInset,
        end: BifrostSpace.s8,
        top: BifrostSpace.s8,
        bottom: BifrostSpace.s8,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              'Now playing',
              style: text.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            onPressed: () {},
            tooltip: 'Previous',
            icon: const Icon(Icons.skip_previous),
          ),
          IconButton(
            onPressed: () {},
            tooltip: 'Play',
            icon: const Icon(Icons.play_arrow),
          ),
          IconButton(
            onPressed: () {},
            tooltip: 'Next',
            icon: const Icon(Icons.skip_next),
          ),
        ],
      ),
    );
  }
}
