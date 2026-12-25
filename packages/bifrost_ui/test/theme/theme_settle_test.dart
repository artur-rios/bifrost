import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// What the theme settles before 0.1.0: identity, text slots and styles,
// transitions and the small corrections of the whole-branch review.

ThemeData _light({bool touch = false}) =>
    BifrostTheme.light(accent: BifrostAccents.heimdall, touchTargets: touch);

Future<void> _pump(WidgetTester t, Widget child, {ThemeData? theme}) {
  return t.pumpWidget(
    MaterialApp(
      theme: theme ?? _light(),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

TextStyle _styleOf(WidgetTester t, String text) =>
    t.renderObject<RenderParagraph>(find.text(text)).text.style!;

class _ThemeProbe extends StatelessWidget {
  const _ThemeProbe(this.builds);

  final List<int> builds;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    builds.add(1);
    return const SizedBox();
  }
}

void main() {
  group('the same theme twice', () {
    test(
      'GivenTheSameArguments_WhenAThemeIsBuiltTwice_ThenItIsTheSameInstance',
      () {
        for (final touch in [false, true]) {
          expect(
            identical(
              BifrostTheme.light(
                accent: BifrostAccents.heimdall,
                touchTargets: touch,
              ),
              BifrostTheme.light(
                accent: BifrostAccents.heimdall,
                touchTargets: touch,
              ),
            ),
            isTrue,
          );
          expect(
            identical(
              BifrostTheme.dark(
                accent: BifrostAccents.moneta,
                touchTargets: touch,
              ),
              BifrostTheme.dark(
                accent: BifrostAccents.moneta,
                touchTargets: touch,
              ),
            ),
            isTrue,
          );
        }
      },
    );

    test(
      'GivenAnEqualAccentNotConst_WhenAThemeIsBuilt_ThenItIsTheCachedInstance',
      () {
        final accent = BifrostAccent(
          light: BifrostAccents.heimdall.light,
          dark: BifrostAccents.heimdall.dark,
        );

        expect(accent, BifrostAccents.heimdall);
        expect(accent.hashCode, BifrostAccents.heimdall.hashCode);
        expect(
          identical(
            BifrostTheme.light(accent: accent, touchTargets: true),
            BifrostTheme.light(
              accent: BifrostAccents.heimdall,
              touchTargets: true,
            ),
          ),
          isTrue,
        );
      },
    );

    test(
      'GivenOtherArguments_WhenThemesAreBuilt_ThenTheyAreDifferentInstances',
      () {
        final a = BifrostTheme.light(
          accent: BifrostAccents.heimdall,
          touchTargets: true,
        );

        expect(
          identical(
            a,
            BifrostTheme.light(
              accent: BifrostAccents.moneta,
              touchTargets: true,
            ),
          ),
          isFalse,
        );
        expect(
          identical(
            a,
            BifrostTheme.dark(
              accent: BifrostAccents.heimdall,
              touchTargets: true,
            ),
          ),
          isFalse,
        );
        expect(
          identical(
            a,
            BifrostTheme.light(
              accent: BifrostAccents.heimdall,
              touchTargets: false,
            ),
          ),
          isFalse,
        );
      },
    );

    test('GivenTwoResolvedColourSets_WhenCompared_ThenEqualTokensAreEqual', () {
      BifrostColors resolve(BifrostAccent a) =>
          BifrostColors.resolve(brightness: Brightness.dark, accent: a);

      expect(resolve(BifrostAccents.orpheus), resolve(BifrostAccents.orpheus));
      expect(
        resolve(BifrostAccents.orpheus).hashCode,
        resolve(BifrostAccents.orpheus).hashCode,
      );
      expect(
        resolve(BifrostAccents.orpheus),
        isNot(resolve(BifrostAccents.mosaic)),
      );
    });

    testWidgets(
      'GivenAParentOfMaterialApp_WhenItRebuildsWithAFreshlyRequestedTheme_ThenNoThemeDependentRebuilds',
      (t) async {
        final builds = <int>[];
        late StateSetter rebuild;
        await t.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return MaterialApp(
                theme: BifrostTheme.light(accent: BifrostAccents.heimdall),
                home: _ThemeProbe(builds),
              );
            },
          ),
        );
        expect(builds, hasLength(1));

        // The rebuild's own frame rebuilds the route's page (the Navigator
        // refreshes its routes); a theme that is not identical then animates
        // and rebuilds every dependent on each following frame.
        rebuild(() {});
        await t.pump();
        final afterRebuild = builds.length;
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }

        expect(builds, hasLength(afterRebuild));
      },
    );
  });

  group('every text slot', () {
    test('GivenTheTextTheme_WhenEverySlotIsRead_ThenEachFollowsTheScale', () {
      final tt = _light().textTheme;
      void style(TextStyle? s, double size, FontWeight weight, [double? line]) {
        expect(s, isNotNull);
        expect(s!.fontSize, size);
        expect(s.fontWeight, weight);
        if (line != null) expect(s.height! * size, closeTo(line, 0.001));
        expect(s.fontFamily, 'packages/bifrost_ui/Geist');
      }

      style(tt.displayLarge, 52, FontWeight.w800, 52);
      style(tt.displayMedium, 40, FontWeight.w800, 42);
      style(tt.displaySmall, 34, FontWeight.w800, 36);
      for (final s in [
        tt.headlineLarge,
        tt.headlineMedium,
        tt.headlineSmall,
        tt.titleLarge,
      ]) {
        style(s, 21, FontWeight.w800, 28);
      }
      style(tt.titleMedium, 15.5, FontWeight.w700, 22);
      style(tt.titleSmall, 15, FontWeight.w600, 22);
      style(tt.bodyLarge, 15, FontWeight.w400, 24);
      style(tt.bodyMedium, 15, FontWeight.w400, 22);
      style(tt.bodySmall, 13.5, FontWeight.w400, 20);
      style(tt.labelLarge, 15, FontWeight.w700, 22);
      style(tt.labelMedium, 13.5, FontWeight.w600, 20);
      style(tt.labelSmall, 12, FontWeight.w700, 16);
      expect(tt.labelSmall!.letterSpacing, closeTo(12 * 0.07, 0.001));
    });
  });

  group('public text styles', () {
    testWidgets(
      'GivenMonoAndBodyStrong_WhenUsedInAText_ThenTheyTakeTheAmbientColour',
      (t) async {
        await _pump(
          t,
          Column(
            children: [
              Text('id', style: BifrostTextStyles.mono),
              Text('strong', style: BifrostTextStyles.bodyStrong),
            ],
          ),
        );

        final mono = _styleOf(t, 'id');
        expect(mono.fontFamily, 'packages/bifrost_ui/JetBrains Mono');
        expect(mono.fontSize, 13);
        expect(mono.height! * 13, closeTo(20, 0.001));
        expect(mono.fontWeight, FontWeight.w400);
        expect(BifrostTextStyles.mono.color, isNull);
        final strong = _styleOf(t, 'strong');
        expect(strong.fontFamily, 'packages/bifrost_ui/Geist');
        expect(strong.fontWeight, FontWeight.w600);
        expect(strong.fontSize, 15);
        expect(BifrostTextStyles.bodyStrong.color, isNull);
        // The ambient colour of the Scaffold's body.
        expect(strong.color, const Color(0xFF0A0A0A));
      },
    );
  });

  group('page transition', () {
    testWidgets(
      'GivenARouteIsPushed_WhenItFades_ThenTheOpacityIsDrivenNotACurvedAnimation',
      (t) async {
        final navigator = GlobalKey<NavigatorState>();
        await t.pumpWidget(
          MaterialApp(
            navigatorKey: navigator,
            theme: _light(),
            home: const Scaffold(body: Text('First')),
          ),
        );
        unawaited(
          navigator.currentState!.push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('Second')),
            ),
          ),
        );
        await t.pump();
        await t.pump(const Duration(milliseconds: 100));

        final fades = find
            .ancestor(
              of: find.text('Second'),
              matching: find.byType(FadeTransition),
            )
            .evaluate()
            .map((e) => (e.widget as FadeTransition).opacity);
        expect(fades, isNotEmpty);
        expect(fades.any((o) => o is CurvedAnimation), isFalse);
        expect(fades.any((o) => o.value > 0 && o.value < 1), isTrue);
      },
    );
  });

  group('selected segment', () {
    testWidgets(
      'GivenASegmentedButton_WhenASegmentIsSelected_ThenItsLabelIsTheAccent',
      (t) async {
        await _pump(
          t,
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 1, label: Text('One')),
              ButtonSegment(value: 2, label: Text('Two')),
            ],
            selected: const {1},
            onSelectionChanged: (_) {},
          ),
        );

        expect(_styleOf(t, 'One').color, const Color(0xFF1459B3));
        expect(_styleOf(t, 'Two').color, const Color(0xFF0A0A0A));
      },
    );
  });

  group('small corrections', () {
    test('GivenTheTheme_WhenTheDividerColourIsRead_ThenItIsTheBorder', () {
      for (final theme in [
        _light(),
        BifrostTheme.dark(accent: BifrostAccents.heimdall),
      ]) {
        final border = theme.extension<BifrostColors>()!.border;
        expect(theme.dividerColor, border);
        expect(theme.dividerTheme.color, border);
      }
    });

    testWidgets('GivenAShortAlertDialog_WhenShown_ThenItIsAtLeast280Wide', (
      t,
    ) async {
      await _pump(
        t,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const AlertDialog(title: Text('Sure?')),
            ),
            child: const Text('Open'),
          ),
        ),
      );
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();

      final material = find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(Material),
          )
          .first;
      expect(t.getSize(material).width, greaterThanOrEqualTo(280));
    });

    for (final touch in [false, true]) {
      testWidgets(
        'GivenAFieldWithPrefixAndSuffixIcons_WhenRendered${touch ? 'Touch' : 'Mouse'}_ThenItIsAsHighAsAPlainField',
        (t) async {
          await _pump(
            t,
            SizedBox(
              width: 300,
              child: Column(
                children: [
                  const TextField(
                    key: ValueKey('plain'),
                    decoration: InputDecoration(labelText: 'Email'),
                  ),
                  TextField(
                    key: const ValueKey('icons'),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        onPressed: () {},
                        tooltip: 'Show',
                        icon: const Icon(Icons.visibility),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            theme: _light(touch: touch),
          );

          expect(
            t.getSize(find.byKey(const ValueKey('icons'))).height,
            t.getSize(find.byKey(const ValueKey('plain'))).height,
          );
          expect(
            t.getSize(find.byKey(const ValueKey('plain'))).height,
            touch ? 48 : 44,
          );
        },
      );
    }

    testWidgets(
      'GivenAListTileWithTrailingText_WhenRendered_ThenItIsSmallInMuted',
      (t) async {
        await _pump(
          t,
          const SizedBox(
            width: 300,
            child: ListTile(title: Text('Members'), trailing: Text('12')),
          ),
        );

        final trailing = _styleOf(t, '12');
        expect(trailing.fontSize, 13.5);
        expect(trailing.fontWeight, FontWeight.w400);
        expect(trailing.color, const Color(0xFF5C5C5C));
      },
    );
  });

  group('even leading', () {
    test('GivenEveryStyleOfTheScale_WhenRead_ThenItsLeadingIsEven', () {
      final tt = _light().textTheme;
      for (final s in [
        tt.displayLarge,
        tt.displayMedium,
        tt.displaySmall,
        tt.headlineLarge,
        tt.headlineMedium,
        tt.headlineSmall,
        tt.titleLarge,
        tt.titleMedium,
        tt.titleSmall,
        tt.bodyLarge,
        tt.bodyMedium,
        tt.bodySmall,
        tt.labelLarge,
        tt.labelMedium,
        tt.labelSmall,
        BifrostTextStyles.mono,
        BifrostTextStyles.bodyStrong,
      ]) {
        expect(s!.leadingDistribution, TextLeadingDistribution.even);
      }
    });
  });
}
