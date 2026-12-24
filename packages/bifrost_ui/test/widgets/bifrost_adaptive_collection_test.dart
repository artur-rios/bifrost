import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

class _User {
  const _User(this.name, this.email);

  final String name;
  final String email;
}

const _users = [_User('Ada', 'ada@x.io'), _User('Linus', 'linus@x.io')];

BifrostAdaptiveCollection<_User> _collection({
  List<_User> items = _users,
  ValueChanged<_User>? onTap,
  BifrostWindowClass? windowClass,
}) {
  return BifrostAdaptiveCollection<_User>(
    items: items,
    onTap: onTap,
    windowClass: windowClass,
    columns: [
      BifrostColumn<_User>(label: 'Name', cell: (_, u) => Text(u.name)),
      BifrostColumn<_User>(
        label: 'Email',
        cell: (_, u) => Text(u.email),
        hideInMedium: true,
      ),
    ],
    cardBuilder: (_, u) => Text('card ${u.name}'),
  );
}

void main() {
  testWidgets('GivenCompact_WhenRendered_ThenItShowsCardsAndNoTable', (
    t,
  ) async {
    sizeWindow(t, 360);

    await pumpBody(t, _collection());

    expect(find.byType(DataTable), findsNothing);
    expect(find.byType(Card), findsNWidgets(2));
    expect(find.text('card Ada'), findsOneWidget);
    expect(find.text('card Linus'), findsOneWidget);
  });

  testWidgets('GivenMedium_WhenRendered_ThenTheHiddenColumnIsDropped', (
    t,
  ) async {
    sizeWindow(t, 800);

    await pumpBody(t, _collection());

    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Email'), findsNothing);
    expect(find.text('ada@x.io'), findsNothing);
    expect(find.text('Ada'), findsOneWidget);
  });

  testWidgets('GivenExpanded_WhenRendered_ThenAllColumnsShow', (t) async {
    sizeWindow(t, 1280);

    await pumpBody(t, _collection());

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('ada@x.io'), findsOneWidget);
  });

  testWidgets('GivenAWindowClass_WhenGiven_ThenItOverridesTheWidth', (t) async {
    sizeWindow(t, 360);

    await pumpBody(t, _collection(windowClass: BifrostWindowClass.wide));

    expect(find.byType(DataTable), findsOneWidget);
  });

  testWidgets('GivenOnTapOnACard_WhenTapped_ThenItReportsTheItem', (t) async {
    sizeWindow(t, 360);
    _User? tapped;

    await pumpBody(t, _collection(onTap: (u) => tapped = u));
    await t.tap(find.text('card Linus'));

    expect(tapped?.name, 'Linus');
    expect(
      t.getSize(find.byType(InkWell).first).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('GivenCardsWithoutOnTap_WhenRendered_ThenThereIsNoInkWell', (
    t,
  ) async {
    sizeWindow(t, 360);

    await pumpBody(t, _collection());

    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('GivenOnTapOnATable_WhenARowIsTapped_ThenItReportsTheItem', (
    t,
  ) async {
    sizeWindow(t, 1280);
    _User? tapped;

    await pumpBody(t, _collection(onTap: (u) => tapped = u));
    await t.tap(find.text('Ada'));

    expect(tapped?.name, 'Ada');
    expect(find.byType(Checkbox), findsNothing);
  });

  testWidgets('GivenNoItems_WhenRendered_ThenNothingShowsAndNothingThrows', (
    t,
  ) async {
    for (final width in [360.0, 800.0, 1280.0]) {
      sizeWindow(t, width);

      await pumpBody(t, _collection(items: const []));

      expect(find.byType(DataTable), findsNothing);
      expect(find.byType(Card), findsNothing);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('GivenAPageHeaderAbove_WhenInAScrollView_ThenItLaysOut', (
    t,
  ) async {
    for (final width in [360.0, 800.0, 1280.0]) {
      sizeWindow(t, width);

      await pumpBody(
        t,
        SingleChildScrollView(
          child: Column(
            children: [
              const BifrostPageHeader(title: 'Users'),
              _collection(),
            ],
          ),
        ),
      );

      expect(t.takeException(), isNull);
      expect(find.text('Users'), findsOneWidget);
    }
  });

  testWidgets(
    'GivenATableWiderThanTheRoom_WhenRendered_ThenItScrollsSideways',
    (t) async {
      sizeWindow(t, 700);

      await pumpBody(
        t,
        SingleChildScrollView(
          child: BifrostAdaptiveCollection<_User>(
            items: _users,
            cardBuilder: (_, _) => const SizedBox(),
            windowClass: BifrostWindowClass.expanded,
            columns: [
              for (var i = 0; i < 6; i++)
                BifrostColumn<_User>(
                  label: 'Column $i with a long label',
                  cell: (_, u) => Text(u.email),
                ),
            ],
          ),
        ),
      );

      expect(t.takeException(), isNull);
    },
  );

  testWidgets('GivenLongTextAtDoubleSize_WhenRendered_ThenNoOverflow', (
    t,
  ) async {
    for (final width in [360.0, 800.0]) {
      sizeWindow(t, width);

      await pumpBody(
        t,
        SingleChildScrollView(
          child: BifrostAdaptiveCollection<_User>(
            items: const [_User('A very long name that wraps', 'long@mail.io')],
            onTap: (_) {},
            columns: [
              BifrostColumn<_User>(label: 'Name', cell: (_, u) => Text(u.name)),
            ],
            cardBuilder: (_, u) => Text(u.name),
          ),
        ),
        textScale: 2,
      );

      expect(t.takeException(), isNull);
    }
  });

  testWidgets('GivenTheCollection_WhenChecked_ThenContrastAndTargetsPass', (
    t,
  ) async {
    for (final theme in [lightTheme(), darkTheme()]) {
      for (final width in [360.0, 1280.0]) {
        sizeWindow(t, width);
        final handle = t.ensureSemantics();

        await pumpBody(t, _collection(onTap: (_) {}), theme: theme);

        await expectLater(t, meetsGuideline(textContrastGuideline));
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      }
    }
  });
}
