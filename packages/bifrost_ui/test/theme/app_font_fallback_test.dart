import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The names the theme of 0.2.0 resolves its families to, typed out: a
/// package's family is registered under `packages/<package>/<family>`.
const String _geist = 'packages/bifrost_ui/Geist';
const String _jetBrainsMono = 'packages/bifrost_ui/JetBrains Mono';

/// What an app gives, as Chimera does on the web.
const List<String> _appFamilies = <String>['Roboto', 'Noto Color Emoji'];

typedef _Build = ThemeData Function({
  required BifrostAccent accent,
  bool? touchTargets,
  List<String> fontFamilyFallback,
});

const Map<String, _Build> _builds = <String, _Build>{
  'Light': BifrostTheme.light,
  'Dark': BifrostTheme.dark,
};

/// The states a [WidgetStateProperty] of a text style is read in.
const List<Set<WidgetState>> _states = <Set<WidgetState>>[
  <WidgetState>{},
  <WidgetState>{WidgetState.selected},
  <WidgetState>{WidgetState.disabled},
  <WidgetState>{WidgetState.hovered},
  <WidgetState>{WidgetState.error},
];

/// Every [TextStyle] [theme] holds, by the path of its diagnostics: the text
/// themes and every component theme describe their properties, a button's
/// style included, so nothing the theme sets is missed by a hand-made list.
///
/// Material's [Typography] is left out: its styles are the templates
/// `ThemeData` and `Theme.of` merge the text themes into, which carry no
/// family, and no text is drawn in them.
Map<String, TextStyle> _styles(ThemeData theme) {
  final found = <String, TextStyle>{};

  void visit(String path, Object? value, int depth) {
    if (depth > 8 || value == null || value is Typography) return;
    if (value is TextStyle) {
      found[path] = value;
    } else if (value is WidgetStateProperty) {
      for (final states in _states) {
        visit('$path$states', value.resolve(states), depth + 1);
      }
    } else if (value is Iterable && value is! String) {
      var i = 0;
      for (final element in value) {
        visit('$path[${i++}]', element, depth + 1);
      }
    } else if (value is Diagnosticable) {
      for (final property in value.toDiagnosticsNode().getProperties()) {
        visit('$path.${property.name}', property.value, depth + 1);
      }
    }
  }

  visit('theme', theme, 0);

  return found;
}

/// Some of the paths [_styles] must reach, so the walk is not vacuous: the
/// text themes, the app bar, buttons, inputs, list tiles, chips, dialogs,
/// tooltips, the data table and the navigation.
const List<String> _mustReach = <String>[
  'theme.textTheme.bodyMedium',
  'theme.primaryTextTheme.bodyMedium',
  'theme.appBarTheme.titleTextStyle',
  'theme.elevatedButtonTheme.style.textStyle{}',
  'theme.filledButtonTheme.style.textStyle{}',
  'theme.outlinedButtonTheme.style.textStyle{}',
  'theme.textButtonTheme.style.textStyle{}',
  'theme.inputDecorationTheme.labelStyle',
  'theme.listTileTheme.titleTextStyle',
  'theme.chipTheme.labelStyle',
  'theme.dialogTheme.titleTextStyle',
  'theme.tooltipTheme.textStyle',
  'theme.dataTableTheme.dataTextStyle',
  'theme.navigationRailTheme.selectedLabelTextStyle',
  'theme.navigationBarTheme.labelTextStyle{}',
];

void main() {
  for (final MapEntry(key: name, value: build) in _builds.entries) {
    test('GivenAnAppsFallbackFamilies_WhenTheThemeIsBuilt_ThenEveryTextStyleNamesThemUnprefixedAfterBifrostsOwn'
        '_$name', () {
      final theme = build(
        accent: BifrostAccents.heimdall,
        fontFamilyFallback: _appFamilies,
      );

      final styles = _styles(theme);

      expect(styles.keys, containsAll(_mustReach));
      for (final MapEntry(key: path, value: style) in styles.entries) {
        expect(style.fontFamilyFallback, <String>[
          _jetBrainsMono,
          ..._appFamilies,
        ], reason: path);
        expect(style.fontFamily, anyOf(_geist, _jetBrainsMono), reason: path);
      }
    });

    test(
      'GivenNoFallbackFamilies_WhenTheThemeIsBuilt_ThenItIsTheThemeOfToday_$name',
      () {
        final theme = build(accent: BifrostAccents.heimdall);

        final styles = _styles(theme);

        expect(styles.keys, containsAll(_mustReach));
        for (final MapEntry(key: path, value: style) in styles.entries) {
          expect(style.fontFamilyFallback, <String>[
            _jetBrainsMono,
          ], reason: path);
          expect(style.fontFamily, anyOf(_geist, _jetBrainsMono), reason: path);
        }
        expect(
          build(accent: BifrostAccents.heimdall, fontFamilyFallback: []),
          same(theme),
        );
      },
    );

    test(
      'GivenTwoFallbackLists_WhenThemesAreBuilt_ThenTheCacheKeepsThemApart_$name',
      () {
        ThemeData themed(List<String> families) => build(
          accent: BifrostAccents.heimdall,
          fontFamilyFallback: families,
        );

        final emoji = themed(<String>['Noto Color Emoji']);
        final both = themed(<String>['Roboto', 'Noto Color Emoji']);

        expect(emoji, isNot(same(both)));
        expect(emoji, isNot(same(themed(const <String>[]))));
        // Equal lists are one key, whichever list object carries them.
        expect(themed(<String>['Noto Color Emoji']), same(emoji));
        expect(emoji.textTheme.bodyMedium!.fontFamilyFallback, <String>[
          _jetBrainsMono,
          'Noto Color Emoji',
        ]);
        expect(both.textTheme.bodyMedium!.fontFamilyFallback, <String>[
          _jetBrainsMono,
          'Roboto',
          'Noto Color Emoji',
        ]);
      },
    );
  }

  test('GivenAListAnAppChangesLater_WhenTheThemeWasBuiltFromIt_ThenTheThemeKeepsTheFamiliesItWasGiven', () {
    final families = <String>['Later Changed'];
    final theme = BifrostTheme.light(
      accent: BifrostAccents.heimdall,
      fontFamilyFallback: families,
    );

    families.add('Added');

    expect(theme.textTheme.bodyMedium!.fontFamilyFallback, <String>[
      _jetBrainsMono,
      'Later Changed',
    ]);
    expect(
      BifrostTheme.light(
        accent: BifrostAccents.heimdall,
        fontFamilyFallback: <String>['Later Changed'],
      ),
      same(theme),
    );
  });

  test('GivenTheStaticMonoStyle_WhenAnAppAddsItsFamiliesToItsFallback_ThenTheyFollowBifrostsOwnUnprefixed', () {
    // The recipe docs/adopting.md gives: no `packages/…` name typed.
    final mono = BifrostTextStyles.mono.copyWith(
      fontFamilyFallback: <String>[
        ...?BifrostTextStyles.mono.fontFamilyFallback,
        ..._appFamilies,
      ],
    );

    expect(mono.fontFamily, _jetBrainsMono);
    expect(mono.fontFamilyFallback, <String>[_jetBrainsMono, ..._appFamilies]);
  });

  test('GivenTheStaticStyles_WhenRead_ThenTheyNameTheFamiliesOfToday', () {
    expect(BifrostTextStyles.mono.fontFamily, _jetBrainsMono);
    expect(BifrostTextStyles.mono.fontFamilyFallback, <String>[_jetBrainsMono]);
    expect(BifrostTextStyles.bodyStrong.fontFamily, _geist);
    expect(BifrostTextStyles.bodyStrong.fontFamilyFallback, <String>[
      _jetBrainsMono,
    ]);
  });
}
