import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const List<BifrostDestination> _destinations = <BifrostDestination>[
  BifrostDestination(icon: Icons.home_outlined, label: 'Home'),
  BifrostDestination(icon: Icons.settings_outlined, label: 'Settings'),
];

final Map<String, ThemeData Function()> _themes =
    <String, ThemeData Function()>{
      'Light': () => BifrostTheme.light(accent: BifrostAccents.heimdall),
      'Dark': () => BifrostTheme.dark(accent: BifrostAccents.heimdall),
    };

Widget _shell(ThemeData theme) => MaterialApp(
  theme: theme,
  home: BifrostScaffold(
    destinations: _destinations,
    selectedIndex: 0,
    onDestinationSelected: (_) {},
    appBar: AppBar(
      title: const Text('Page'),
      actions: <Widget>[
        IconButton(icon: const Icon(Icons.logout), onPressed: () {}),
      ],
    ),
    body: const SizedBox(),
  ),
);

void _size(WidgetTester t, double width, double height) {
  t.view.physicalSize = Size(width, height);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// Pumps frames through the button themes' animation, so that a theme lerp
/// that fails mid-way surfaces, and checks nothing was thrown.
Future<void> _frames(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 50));
    expect(t.takeException(), isNull);
  }
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
}

void main() {
  for (final MapEntry(key: name, value: theme) in _themes.entries) {
    group(name, () {
      // Brought from heimdall-ui's report: the short form's headline title
      // was lerped against the display title by the action's AnimatedTheme.
      testWidgets(
        'GivenAMediumShellWithAnAction_WhenTheKeyboardMakesItShort_ThenNothingThrows',
        (t) async {
          _size(t, 900, 800);
          await t.pumpWidget(_shell(theme()));
          await t.pumpAndSettle();

          t.view.viewInsets = const FakeViewPadding(bottom: 380);
          addTearDown(t.view.resetViewInsets);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        },
      );

      testWidgets(
        'GivenA900By800ShellWithAnAction_WhenTheKeyboardOpensAndCloses_ThenNothingThrowsInAnyFrame',
        (t) async {
          _size(t, 900, 800);
          await t.pumpWidget(_shell(theme()));
          await t.pumpAndSettle();

          t.view.viewInsets = const FakeViewPadding(bottom: 380);
          addTearDown(t.view.resetViewInsets);
          await _frames(t);
          t.view.resetViewInsets();
          await _frames(t);
        },
      );

      testWidgets(
        'GivenATallShellWithAnAction_WhenResizedFrom1200To800To500_ThenNothingThrowsInAnyFrame',
        (t) async {
          _size(t, 1200, 800);
          await t.pumpWidget(_shell(theme()));
          await t.pumpAndSettle();

          for (final width in [800.0, 500.0, 800.0, 1200.0]) {
            t.view.physicalSize = Size(width, 800);
            await _frames(t);
          }
        },
      );
    });
  }
}
