import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The status bar's height in these tests.
const double _statusBar = 24;

const List<BifrostDestination> _destinations = <BifrostDestination>[
  BifrostDestination(icon: Icons.circle_outlined, label: 'One'),
  BifrostDestination(icon: Icons.square_outlined, label: 'Two'),
  BifrostDestination(icon: Icons.star_outline, label: 'Three'),
];

void _size(WidgetTester t, double width, double height) {
  t.view.physicalSize = Size(width, height);
  t.view.devicePixelRatio = 1;
  t.view.padding = const FakeViewPadding(top: _statusBar, bottom: 16);
  addTearDown(t.view.reset);
}

ThemeData _theme(Brightness brightness) => brightness == Brightness.light
    ? BifrostTheme.light(accent: BifrostAccents.heimdall, touchTargets: true)
    : BifrostTheme.dark(accent: BifrostAccents.heimdall, touchTargets: true);

Future<void> _pump(WidgetTester t, Brightness brightness, Widget home) async {
  await t.pumpWidget(MaterialApp(theme: _theme(brightness), home: home));
  await t.pumpAndSettle();
}

/// The style the engine is given for the status bar: the one found where
/// Flutter samples it, in the middle of the status bar.
SystemUiOverlayStyle? _statusBarStyle(WidgetTester t) {
  final width = t.view.physicalSize.width / t.view.devicePixelRatio;

  return t.binding.renderViews.first.debugLayer!.find<SystemUiOverlayStyle>(
    Offset(width / 2, _statusBar / 2),
  );
}

/// The style the engine is given for Android's navigation bar.
SystemUiOverlayStyle? _navigationBarStyle(WidgetTester t) {
  final window = t.view.physicalSize / t.view.devicePixelRatio;

  return t.binding.renderViews.first.debugLayer!.find<SystemUiOverlayStyle>(
    Offset(window.width / 2, window.height - 1 - 16 / 2),
  );
}

Widget _shell({PreferredSizeWidget? appBar, Widget? body}) => BifrostScaffold(
  destinations: _destinations,
  selectedIndex: 0,
  onDestinationSelected: (_) {},
  appBar: appBar,
  body: body ?? const SizedBox.expand(),
);

/// A screen in the shell's body that owns its bar.
Widget _screenOwningItsBar() => _shell(
  body: Builder(
    builder: (context) => Scaffold(
      appBar: bifrostPageBar(context, AppBar(title: const Text('Title'))),
      body: const SizedBox.expand(),
    ),
  ),
);

/// Checks [style] is what Material's AppBar gives a surface of the theme's
/// [brightness]: transparent, icons of the other brightness, and nothing set
/// for the navigation bar.
void _expectStatusBarFor(SystemUiOverlayStyle? style, Brightness brightness) {
  expect(style, isNotNull, reason: 'nothing annotates the status bar');
  final dark = brightness == Brightness.dark;
  expect(style!.statusBarColor, const Color(0x00000000));
  expect(
    style.statusBarIconBrightness,
    dark ? Brightness.light : Brightness.dark,
  );
  expect(style.statusBarBrightness, dark ? Brightness.dark : Brightness.light);
  expect(style.systemNavigationBarColor, isNull);
  expect(style.systemNavigationBarIconBrightness, isNull);
  expect(style.systemNavigationBarDividerColor, isNull);
  expect(style.systemNavigationBarContrastEnforced, isNull);
}

void main() {
  for (final brightness in Brightness.values) {
    final mode = brightness == Brightness.light ? 'Light' : 'Dark';

    group(mode, () {
      testWidgets(
        'GivenACompactShellWhoseScreenOwnsItsBar_WhenRendered_ThenTheStatusBarTakesTheBackgroundsStyle',
        (t) async {
          _size(t, 360, 760);
          await _pump(t, brightness, _screenOwningItsBar());

          _expectStatusBarFor(_statusBarStyle(t), brightness);
        },
      );

      testWidgets(
        'GivenACompactShellWithNoBar_WhenRendered_ThenTheStatusBarTakesTheBackgroundsStyle',
        (t) async {
          _size(t, 360, 760);
          await _pump(t, brightness, _shell());

          _expectStatusBarFor(_statusBarStyle(t), brightness);
        },
      );

      testWidgets(
        'GivenACompactShellWithOneDestinationAndNoBar_WhenRendered_ThenTheStatusBarTakesTheBackgroundsStyle',
        (t) async {
          _size(t, 360, 760);
          await _pump(
            t,
            brightness,
            BifrostScaffold(
              destinations: _destinations.take(1).toList(),
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              body: const SizedBox.expand(),
            ),
          );

          _expectStatusBarFor(_statusBarStyle(t), brightness);
        },
      );

      for (final width in <double>[800, 1200]) {
        for (final owner in <String>['Shell', 'Screen']) {
          testWidgets(
            'GivenA${width.round()}ShellWhoseBarIsThe$owner\'s_WhenRendered_ThenTheStatusBarTakesTheGroundsStyle',
            (t) async {
              _size(t, width, 800);
              await _pump(
                t,
                brightness,
                owner == 'Shell'
                    ? _shell(appBar: AppBar(title: const Text('Title')))
                    : _screenOwningItsBar(),
              );

              final ground = BifrostColors.resolve(
                brightness: brightness,
                accent: BifrostAccents.heimdall,
              ).ground;
              expect(ThemeData.estimateBrightnessForColor(ground), brightness);
              _expectStatusBarFor(_statusBarStyle(t), brightness);
            },
          );
        }
      }

      testWidgets(
        'GivenACompactShellWithItsOwnAppBar_WhenRendered_ThenTheStatusBarStyleIsTheAppBars',
        (t) async {
          _size(t, 360, 760);
          await _pump(
            t,
            brightness,
            Scaffold(appBar: AppBar(title: const Text('Title'))),
          );
          final bare = _statusBarStyle(t);

          await _pump(
            t,
            brightness,
            _shell(appBar: AppBar(title: const Text('Title'))),
          );

          expect(bare, isNotNull);
          expect(_statusBarStyle(t), bare);
        },
      );
    });
  }

  testWidgets(
    'GivenACompactShellWhoseAppBarAnnotatesItsOwnStyle_WhenRendered_ThenTheAppsStyleWins',
    (t) async {
      _size(t, 360, 760);
      const own = SystemUiOverlayStyle(
        statusBarColor: Color(0xFF123456),
        statusBarIconBrightness: Brightness.light,
      );
      await _pump(
        t,
        Brightness.light,
        _shell(
          appBar: const PreferredSize(
            preferredSize: Size.fromHeight(56),
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: own,
              child: SizedBox.expand(),
            ),
          ),
        ),
      );

      expect(_statusBarStyle(t), own);
    },
  );

  testWidgets(
    'GivenAnAppThatStylesTheNavigationBarAboveItsMaterialApp_WhenTheShellIsRendered_ThenItsNavigationBarStyleIsKept',
    (t) async {
      _size(t, 360, 760);
      const navigation = SystemUiOverlayStyle(
        systemNavigationBarColor: Color(0xFF654321),
      );
      await t.pumpWidget(
        AnnotatedRegion<SystemUiOverlayStyle>(
          value: navigation,
          child: MaterialApp(theme: _theme(Brightness.light), home: _shell()),
        ),
      );
      await t.pumpAndSettle();

      expect(_navigationBarStyle(t), navigation);
      _expectStatusBarFor(_statusBarStyle(t), Brightness.light);
    },
  );

  // With no status bar (a desktop window, a phone in full-screen mode) the
  // shell's strip has no height: Flutter samples at the top edge and finds
  // nothing of the shell's there.
  for (final (width, appBar) in <(double, bool)>[(360, false), (1440, true)]) {
    testWidgets(
      'GivenA${width.round()}ShellWithNoTopPadding_WhenTheStatusBarIsSampled_ThenNothingOfTheShellsIsFound',
      (t) async {
        t.view.physicalSize = Size(width, 800);
        t.view.devicePixelRatio = 1;
        t.view.padding = FakeViewPadding.zero;
        addTearDown(t.view.reset);
        await _pump(
          t,
          Brightness.light,
          _shell(appBar: appBar ? AppBar(title: const Text('Title')) : null),
        );

        final style = t.binding.renderViews.first.debugLayer!
            .find<SystemUiOverlayStyle>(Offset(width / 2, 0));
        expect(style, isNull);
      },
    );
  }

  // A route on the root navigator (a full-screen form, a detail page pushed
  // over the shell) is above the shell: its AppBar sets the status bar.
  for (final width in <double>[360, 1440]) {
    testWidgets(
      'GivenA${width.round()}Shell_WhenARouteWithAnAppBarIsPushedOverIt_ThenTheRoutesStyleWins',
      (t) async {
        _size(t, width, 800);
        const own = SystemUiOverlayStyle(
          statusBarColor: Color(0xFF123456),
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        );
        final navigator = GlobalKey<NavigatorState>();
        await t.pumpWidget(
          MaterialApp(
            theme: _theme(Brightness.light),
            navigatorKey: navigator,
            home: _shell(appBar: AppBar(title: const Text('Shell'))),
          ),
        );
        await t.pumpAndSettle();
        _expectStatusBarFor(_statusBarStyle(t), Brightness.light);

        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              appBar: AppBar(
                title: const Text('Detail'),
                systemOverlayStyle: own,
              ),
            ),
          ),
        );
        await t.pumpAndSettle();

        expect(_statusBarStyle(t), own);
      },
    );
  }
}
