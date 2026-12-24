import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A window the shell draws the app's [AppBar] in, and the page inset its
/// toolbar lines up with.
typedef _Window = ({String name, double width, double height, double inset});

const List<_Window> _windows = <_Window>[
  (name: 'Compact360', width: 360, height: 800, inset: 16),
  (name: 'Medium800', width: 800, height: 800, inset: 24),
  (name: 'Expanded1200', width: 1200, height: 800, inset: 40),
  (name: 'Short800By400', width: 800, height: 400, inset: 24),
];

const List<BifrostDestination> _destinations = <BifrostDestination>[
  BifrostDestination(icon: Icons.circle_outlined, label: 'One'),
  BifrostDestination(icon: Icons.square_outlined, label: 'Two'),
  BifrostDestination(icon: Icons.star_outline, label: 'Three'),
];

void _size(WidgetTester t, double width, double height) {
  t.view.physicalSize = Size(width, height);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Future<void> _pump(
  WidgetTester t,
  PreferredSizeWidget appBar, {
  bool touch = true,
  TextDirection direction = TextDirection.ltr,
  List<BifrostDestination> destinations = _destinations,
}) async {
  await t.pumpWidget(
    MaterialApp(
      theme: BifrostTheme.light(
        accent: BifrostAccents.heimdall,
        touchTargets: touch,
      ),
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: BifrostScaffold(
        destinations: destinations,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        appBar: appBar,
        body: const Text('content'),
      ),
    ),
  );
  await t.pumpAndSettle();
}

/// The surface the toolbar sits on: the content panel from medium up, the
/// window in a compact one.
Rect _surface(WidgetTester t) {
  final panel = find.ancestor(
    of: find.byType(AppBar),
    matching: find.byType(BifrostPanel),
  );
  if (panel.evaluate().isNotEmpty) return t.getRect(panel);

  return Offset.zero & t.view.physicalSize / t.view.devicePixelRatio;
}

/// The 24 px glyph of [icon] in the app bar, not its button's box.
Rect _glyph(WidgetTester t, IconData icon) => t.getRect(
  find.descendant(of: find.byType(AppBar), matching: find.byIcon(icon)),
);

Finder _button(IconData icon) =>
    find.ancestor(of: find.byIcon(icon), matching: find.byType(IconButton));

AppBar _bar({
  bool leading = false,
  bool actions = false,
  String title = 'Title',
  double? titleSpacing,
  double? leadingWidth,
  EdgeInsetsGeometry? actionsPadding,
}) => AppBar(
  leading: leading
      ? IconButton(
          onPressed: () {},
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
        )
      : null,
  title: Text(title),
  titleSpacing: titleSpacing,
  leadingWidth: leadingWidth,
  actionsPadding: actionsPadding,
  actions: actions
      ? <Widget>[
          IconButton(
            onPressed: () {},
            tooltip: 'Search',
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: () {},
            tooltip: 'More',
            icon: const Icon(Icons.more_vert),
          ),
        ]
      : null,
);

void main() {
  for (final w in _windows) {
    testWidgets(
      'GivenNoLeadingIn${w.name}_WhenRendered_ThenTheTitleIsAtThePageInset',
      (t) async {
        _size(t, w.width, w.height);
        await _pump(t, _bar());

        expect(t.getRect(find.text('Title')).left - _surface(t).left, w.inset);
      },
    );

    testWidgets(
      'GivenABackButtonIn${w.name}_WhenRendered_ThenItsGlyphIsAtThePageInsetAndTheTitleFollowsIt',
      (t) async {
        _size(t, w.width, w.height);
        await _pump(t, _bar(leading: true));

        final glyph = _glyph(t, Icons.arrow_back);
        expect(glyph.width, 24);
        expect(glyph.left - _surface(t).left, w.inset);
        final gap = t.getRect(find.text('Title')).left - glyph.right;
        expect(gap, inInclusiveRange(12, 28));
      },
    );

    testWidgets(
      'GivenActionsIn${w.name}_WhenRendered_ThenTheLastGlyphEndsAtThePageInsetAndTheTargetsKeepTheirSize',
      (t) async {
        _size(t, w.width, w.height);
        await _pump(t, _bar(leading: true, actions: true));

        final surface = _surface(t);
        expect(surface.right - _glyph(t, Icons.more_vert).right, w.inset);
        for (final icon in [Icons.arrow_back, Icons.search, Icons.more_vert]) {
          final target = t.getRect(_button(icon));
          expect(target.size, const Size(48, 48), reason: '$icon');
          expect(target.left, greaterThanOrEqualTo(surface.left));
          expect(target.right, lessThanOrEqualTo(surface.right));
        }
      },
    );
  }

  testWidgets(
    'GivenADesktopThemeAtExpandedWidth_WhenRendered_ThenTheGlyphsAreAtThePageInsetAndTheTargetsKeepTheirSize',
    (t) async {
      _size(t, 1200, 800);
      await _pump(t, _bar(leading: true, actions: true), touch: false);

      final surface = _surface(t);
      expect(_glyph(t, Icons.arrow_back).left - surface.left, 40);
      expect(surface.right - _glyph(t, Icons.more_vert).right, 40);
      for (final icon in [Icons.arrow_back, Icons.search, Icons.more_vert]) {
        final target = t.getSize(_button(icon));
        expect(target.width, greaterThanOrEqualTo(BifrostSizes.control));
        expect(target.height, greaterThanOrEqualTo(BifrostSizes.control));
      }
    },
  );

  testWidgets(
    'GivenOneDestinationInACompactWindow_WhenRendered_ThenTheTitleIsAtThePageInset',
    (t) async {
      _size(t, 360, 800);
      await _pump(t, _bar(), destinations: _destinations.take(1).toList());

      expect(t.getRect(find.text('Title')).left, 16);
    },
  );

  testWidgets(
    'GivenACompactWindow_WhenRendered_ThenTheToolbarKeepsItsStandardHeightAndTitle',
    (t) async {
      _size(t, 360, 800);
      await _pump(t, _bar(leading: true, actions: true));

      final theme = BifrostTheme.light(
        accent: BifrostAccents.heimdall,
        touchTargets: true,
      );
      expect(
        t.getSize(find.byType(AppBar)).height,
        theme.appBarTheme.toolbarHeight ?? kToolbarHeight,
      );
      expect(
        t
            .renderObject<RenderParagraph>(find.text('Title'))
            .text
            .style!
            .fontSize,
        BifrostTypeScale.headline.size,
      );
    },
  );

  testWidgets(
    'GivenAPushedRouteAtExpandedWidth_WhenTheBackButtonIsImplied_ThenItsGlyphIsAtThePageInset',
    (t) async {
      _size(t, 1200, 800);
      await _pump(t, _bar());
      final navigator = t.state<NavigatorState>(find.byType(Navigator));
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => BifrostScaffold(
            destinations: _destinations,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            appBar: AppBar(title: const Text('Detail')),
            body: const Text('detail'),
          ),
        ),
      );
      await t.pumpAndSettle();

      final glyph = t.getRect(find.byType(BackButtonIcon));
      final panel = t.getRect(
        find.ancestor(
          of: find.byType(BackButtonIcon),
          matching: find.byType(BifrostPanel),
        ),
      );
      expect(glyph.left - panel.left, 40);
      final gap = t.getRect(find.text('Detail')).left - glyph.right;
      expect(gap, inInclusiveRange(12, 28));
    },
  );

  for (final w in _windows) {
    testWidgets(
      'GivenALongTitleWithABackButtonAndActionsIn${w.name}_WhenRendered_ThenTheTitleEndsBeforeTheActions',
      (t) async {
        _size(t, w.width, w.height);
        await _pump(
          t,
          _bar(leading: true, actions: true, title: 'A very long title ' * 8),
        );

        final title = t.getRect(find.textContaining('A very long title'));
        expect(
          title.right,
          lessThanOrEqualTo(t.getRect(_button(Icons.search)).left),
        );
      },
    );

    testWidgets(
      'GivenALongTitleWithABackButtonAndNoActionsIn${w.name}_WhenRendered_ThenTheTitleEndsAtThePageInset',
      (t) async {
        _size(t, w.width, w.height);
        await _pump(t, _bar(leading: true, title: 'A very long title ' * 8));

        final title = t.getRect(find.textContaining('A very long title'));
        expect(_surface(t).right - title.right, w.inset);
      },
    );

    testWidgets(
      'GivenALongTitleAndNoLeadingOrActionsIn${w.name}_WhenRendered_ThenTheTitleEndsAtThePageInset',
      (t) async {
        _size(t, w.width, w.height);
        await _pump(t, _bar(title: 'A very long title ' * 8));

        final title = t.getRect(find.textContaining('A very long title'));
        expect(_surface(t).right - title.right, w.inset);
      },
    );
  }

  for (final w in _windows) {
    testWidgets(
      'GivenAnAppBarWithItsOwnSpacingIn${w.name}_WhenRendered_ThenItKeepsItsValues',
      (t) async {
        _size(t, w.width, w.height);
        await _pump(
          t,
          _bar(
            leading: true,
            actions: true,
            titleSpacing: 3,
            leadingWidth: 70,
            actionsPadding: const EdgeInsetsDirectional.only(end: 5),
          ),
        );

        final surface = _surface(t);
        final leading = _glyph(t, Icons.arrow_back);
        // The glyph is centred in the app's 70 px leading box.
        expect(leading.left - surface.left, (70 - 24) / 2);
        expect(t.getRect(find.text('Title')).left - surface.left, 70 + 3);
        expect(surface.right - t.getRect(_button(Icons.more_vert)).right, 5);
      },
    );
  }

  testWidgets(
    'GivenAnAppBarThatIsNotAnAppBar_WhenRenderedAtEachWidth_ThenItSpansItsSurface',
    (t) async {
      for (final w in _windows) {
        _size(t, w.width, w.height);
        await _pump(
          t,
          const PreferredSize(
            preferredSize: Size.fromHeight(50),
            child: SizedBox.expand(key: ValueKey('custom')),
          ),
        );

        final custom = t.getRect(find.byKey(const ValueKey('custom')));
        final panel = find.ancestor(
          of: find.byKey(const ValueKey('custom')),
          matching: find.byType(BifrostPanel),
        );
        final surface = panel.evaluate().isEmpty
            ? Offset.zero & Size(w.width, w.height)
            : t.getRect(panel);
        expect(custom.left, surface.left, reason: w.name);
        expect(custom.right, surface.right, reason: w.name);
        expect(custom.height, 50, reason: w.name);
      }
    },
  );

  testWidgets(
    'GivenRightToLeftAtExpandedWidth_WhenRendered_ThenTheToolbarIsTheMirrorImage',
    (t) async {
      _size(t, 1200, 800);
      await _pump(
        t,
        _bar(leading: true, actions: true),
        direction: TextDirection.rtl,
      );

      final surface = _surface(t);
      final leading = _glyph(t, Icons.arrow_back);
      expect(surface.right - leading.right, 40);
      final gap = leading.left - t.getRect(find.text('Title')).right;
      expect(gap, inInclusiveRange(12, 28));
      expect(_glyph(t, Icons.more_vert).left - surface.left, 40);
      for (final icon in [Icons.arrow_back, Icons.search, Icons.more_vert]) {
        final target = t.getRect(_button(icon));
        expect(target.size, const Size(48, 48));
        expect(target.left, greaterThanOrEqualTo(surface.left));
        expect(target.right, lessThanOrEqualTo(surface.right));
      }
    },
  );

  testWidgets(
    'GivenRightToLeftAndNoLeadingAtExpandedWidth_WhenRendered_ThenTheTitleEndsAtThePageInset',
    (t) async {
      _size(t, 1200, 800);
      await _pump(t, _bar(), direction: TextDirection.rtl);

      expect(_surface(t).right - t.getRect(find.text('Title')).right, 40);
    },
  );
}
