import 'dart:math';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The WCAG contrast ratio of two opaque colours.
double _ratio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();

  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

/// A fill on a card must differ from it by more than a rounding step.
const double _minimum = 1.07;

/// A part of a control against what is next to it (WCAG 1.4.11).
const double _control = 3;

/// [c] painted over [under], opaque.
Color _over(Color c, Color under) => Color.alphaBlend(c, under);

final Map<String, ThemeData> _themes = <String, ThemeData>{
  'Light': BifrostTheme.light(
    accent: BifrostAccents.heimdall,
    touchTargets: true,
  ),
  'Dark': BifrostTheme.dark(
    accent: BifrostAccents.heimdall,
    touchTargets: true,
  ),
};

void main() {
  for (final MapEntry(key: name, value: theme) in _themes.entries) {
    // In dark `container` has `raised`'s value on purpose (the dark card is
    // `surface`, so dark needed no new step). The dark half therefore pins
    // that the fills differ from the card and the page, not from `raised`.
    final c = theme.extension<BifrostColors>()!;
    final card = theme.cardTheme.color!;
    final scheme = theme.colorScheme;

    test(
      'GivenThe${name}Theme_WhenTheFillsThatSitOnCardsAreRead_ThenEachStandsOutFromTheCardAndThePage',
      () {
        final roles = <String, Color>{
          'secondaryContainer (tonal button)': scheme.secondaryContainer,
          'surfaceContainerHigh': scheme.surfaceContainerHigh,
          'surfaceContainerHighest': scheme.surfaceContainerHighest,
          'elevated button': theme.elevatedButtonTheme.style!.backgroundColor!
              .resolve(<WidgetState>{})!,
          'search bar': theme.searchBarTheme.backgroundColor!.resolve(
            <WidgetState>{},
          )!,
          'selected list tile': theme.listTileTheme.selectedTileColor!,
          'switch track, off': theme.switchTheme.trackColor!.resolve(
            <WidgetState>{},
          )!,
        };
        for (final MapEntry(key: role, value: color) in roles.entries) {
          expect(color, c.container, reason: role);
          expect(
            _ratio(color, card),
            greaterThanOrEqualTo(_minimum),
            reason: '$role on the card',
          );
          expect(
            _ratio(color, c.background),
            greaterThanOrEqualTo(_minimum),
            reason: '$role on the page',
          );
        }
      },
    );

    test(
      'GivenTheSwitch_WhenThemed${name}_ThenEachThumbStandsOutFromItsTrack',
      () {
        final sw = theme.switchTheme;
        Color thumb(Set<WidgetState> s) => sw.thumbColor!.resolve(s)!;
        Color track(Set<WidgetState> s) => sw.trackColor!.resolve(s)!;
        const off = <WidgetState>{};
        const on = <WidgetState>{WidgetState.selected};

        expect(_ratio(thumb(off), track(off)), greaterThanOrEqualTo(_control));
        expect(_ratio(thumb(on), track(on)), greaterThanOrEqualTo(_control));

        // Disabled parts are exempt from 3:1, but must not vanish, on the
        // page or on a card.
        for (final under in <Color>[c.background, card]) {
          for (final selected in <bool>[false, true]) {
            final s = <WidgetState>{
              WidgetState.disabled,
              if (selected) WidgetState.selected,
            };
            final trackColor = _over(track(s), under);
            final thumbColor = _over(thumb(s), trackColor);
            expect(
              _ratio(thumbColor, trackColor),
              greaterThanOrEqualTo(_minimum),
              reason: 'disabled${selected ? ', on' : ''} over $under',
            );
          }
        }
      },
    );

    testWidgets(
      'GivenAnEmptyStateOnACard_WhenRendered${name}_ThenItsIconDiscIsNotTheCard',
      (t) async {
        await t.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(
              body: Card(
                child: BifrostEmptyState(
                  title: 'No items',
                  icon: Icons.inbox_outlined,
                ),
              ),
            ),
          ),
        );

        final disc =
            t
                    .widget<DecoratedBox>(
                      find
                          .ancestor(
                            of: find.byIcon(Icons.inbox_outlined),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration;
        expect(disc.color, c.container);
        expect(_ratio(disc.color!, card), greaterThanOrEqualTo(_minimum));
      },
    );

    testWidgets(
      'GivenATonalButtonAndANeutralPillOnACard_WhenRendered${name}_ThenTheirFillsAreNotTheCards',
      (t) async {
        await t.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        FilledButton.tonal(
                          onPressed: () {},
                          child: const Text('Manage payment'),
                        ),
                        const BifrostStatusPill(label: 'Owner'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        final cardColor = t
            .widget<Material>(
              find
                  .descendant(
                    of: find.byType(Card),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .color!;
        expect(cardColor, card);
        final button = t
            .widget<Material>(
              find
                  .descendant(
                    of: find.byType(FilledButton),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .color!;
        expect(button, isNot(cardColor));
        expect(_ratio(button, cardColor), greaterThanOrEqualTo(_minimum));
        final pill =
            (t
                        .widget<DecoratedBox>(
                          find
                              .descendant(
                                of: find.byType(BifrostStatusPill),
                                matching: find.byType(DecoratedBox),
                              )
                              .first,
                        )
                        .decoration
                    as ShapeDecoration)
                .color!;
        expect(_ratio(pill, cardColor), greaterThanOrEqualTo(_minimum));
      },
    );
  }
}
