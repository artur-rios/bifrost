import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

const Key _scrollKey = ValueKey('page.scroll');
const String _text = 'kept across window classes';
const double _offset = 120;

/// Compact, a phone on its side (medium and short), wide, a tablet upright
/// (medium) and compact again: every crossing of the 600 px boundary and
/// both directions between the rail's forms.
const List<Size> _sizes = <Size>[
  Size(760, 360),
  Size(1440, 900),
  Size(768, 1024),
  Size(360, 760),
];

List<BifrostDestination> _destinations(int count) => <BifrostDestination>[
  for (var i = 0; i < count; i++)
    BifrostDestination(icon: Icons.circle_outlined, label: 'Place $i'),
];

/// A page as an app writes it: a scroll view holding a text field, with
/// content enough below it that the offset is valid in every window.
Widget _page() => const SingleChildScrollView(
  key: _scrollKey,
  child: Column(
    children: <Widget>[
      SizedBox(height: 200),
      TextField(),
      SizedBox(height: 3000),
    ],
  ),
);

Widget _app(int destinations, Widget body) => MaterialApp(
  theme: lightTheme(),
  home: BifrostScaffold(
    destinations: _destinations(destinations),
    selectedIndex: 0,
    onDestinationSelected: (_) {},
    appBar: AppBar(title: const Text('Page')),
    body: body,
  ),
);

ScrollPosition _position(WidgetTester t) => t
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(_scrollKey),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

/// The page as the user left it: the same field, its text, its focus and
/// the scroll position.
void _expectKept(WidgetTester t, State field, Size size) {
  final reason = 'at ${size.width.toInt()}x${size.height.toInt()}';
  expect(t.takeException(), isNull, reason: reason);
  expect(t.state(find.byType(TextField)), same(field), reason: reason);
  final editable = t.widget<EditableText>(find.byType(EditableText));
  expect(editable.controller.text, _text, reason: reason);
  expect(editable.focusNode.hasPrimaryFocus, isTrue, reason: reason);
  expect(_position(t).pixels, _offset, reason: reason);
}

void main() {
  final bodies = <String, Widget Function()>{
    'APage': _page,
    // An app that worked around 0.1.0 with a key of its own keeps working.
    'APageUnderTheAppsOwnGlobalKey': () => KeyedSubtree(
      key: GlobalKey(debugLabel: 'app.body'),
      child: _page(),
    ),
  };

  for (final count in <int>[0, 1, 3, 7]) {
    for (final MapEntry(key: name, value: body) in bodies.entries) {
      testWidgets(
        'Given${name}In${count}DestinationShell_WhenTheWindowChangesClass_ThenTheFieldTextFocusAndScrollAreKept',
        (t) async {
          sizeWindow(t, 360, 760);
          await t.pumpWidget(_app(count, body()));
          await t.enterText(find.byType(TextField), _text);
          await t.pumpAndSettle();
          _position(t).jumpTo(_offset);
          await t.pumpAndSettle();
          final field = t.state(find.byType(TextField));
          _expectKept(t, field, const Size(360, 760));

          for (final size in _sizes) {
            sizeWindow(t, size.width, size.height);
            await t.pumpAndSettle();
            _expectKept(t, field, size);
          }
        },
      );
    }
  }

  testWidgets(
    'GivenTwoRoutesEachWithAShell_WhenOneIsPushedAndPoppedAcrossAResize_ThenNothingThrows',
    (t) async {
      sizeWindow(t, 360, 760);
      final navigator = GlobalKey<NavigatorState>();
      Widget shell(String title) => BifrostScaffold(
        destinations: _destinations(3),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        appBar: AppBar(title: Text(title)),
        body: _page(),
      );
      await t.pumpWidget(
        MaterialApp(
          theme: lightTheme(),
          navigatorKey: navigator,
          home: shell('First'),
        ),
      );

      navigator.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => shell('Second')),
      );
      // Both shells are built while the route comes in.
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      sizeWindow(t, 1440, 900);
      await t.pump(const Duration(milliseconds: 50));
      expect(t.takeException(), isNull);
      await t.pumpAndSettle();
      expect(find.text('Second'), findsOneWidget);

      navigator.currentState!.pop();
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      sizeWindow(t, 360, 760);
      await t.pump(const Duration(milliseconds: 50));
      expect(t.takeException(), isNull);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsNothing);
    },
  );

  for (final size in <Size>[const Size(360, 760), const Size(1440, 900)]) {
    testWidgets(
      'GivenAShellAt${size.width.toInt()}_WhenTheBodyBecomesAnotherWidget_ThenTheNewBodyIsShown',
      (t) async {
        sizeWindow(t, size.width, size.height);
        final body = ValueNotifier<Widget>(
          const Center(child: CircularProgressIndicator()),
        );
        addTearDown(body.dispose);
        await t.pumpWidget(
          MaterialApp(
            theme: lightTheme(),
            home: ValueListenableBuilder<Widget>(
              valueListenable: body,
              builder: (context, page, _) => BifrostScaffold(
                destinations: _destinations(3),
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                body: page,
              ),
            ),
          ),
        );
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        body.value = const Text('Loaded');
        await t.pumpAndSettle();

        expect(t.takeException(), isNull);
        expect(find.text('Loaded'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );
  }
}
