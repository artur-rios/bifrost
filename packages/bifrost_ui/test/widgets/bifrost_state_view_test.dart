import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

const _long = 'A long message that has to wrap on a phone at double the size';

void main() {
  testWidgets(
    'GivenAnEmptyState_WhenRendered_ThenItShowsTitleMessageAndAction',
    (t) async {
      sizeWindow(t, 400);

      await pumpBody(
        t,
        BifrostEmptyState(
          title: 'No users',
          message: 'Invite someone',
          icon: Icons.person_outline,
          action: FilledButton(onPressed: () {}, child: const Text('Invite')),
        ),
      );

      expect(find.text('No users'), findsOneWidget);
      expect(find.text('Invite someone'), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(find.text('Invite'), findsOneWidget);
    },
  );

  testWidgets('GivenAnErrorStateWithoutRetry_WhenRendered_ThenNoButton', (
    t,
  ) async {
    sizeWindow(t, 400);

    await pumpBody(t, const BifrostErrorState(title: 'Failed'));

    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('GivenAnErrorStateWithRetry_WhenTheButtonIsTapped_ThenItCalls', (
    t,
  ) async {
    sizeWindow(t, 400);
    var calls = 0;

    await pumpBody(
      t,
      BifrostErrorState(title: 'Failed', onRetry: () => calls++),
    );
    await t.tap(find.text('Try again'));

    expect(calls, 1);
  });

  testWidgets('GivenARetryLabel_WhenRendered_ThenItReplacesTheDefault', (
    t,
  ) async {
    sizeWindow(t, 400);

    await pumpBody(
      t,
      BifrostErrorState(title: 'Failed', onRetry: () {}, retryLabel: 'Again'),
    );

    expect(find.text('Again'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('GivenALoadingStateWithLabel_WhenRendered_ThenItIsALiveRegion', (
    t,
  ) async {
    sizeWindow(t, 400);
    final handle = t.ensureSemantics();

    await pumpBody(t, const BifrostLoadingState(label: 'Loading users'));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      t.getSemantics(find.text('Loading users')),
      matchesSemantics(label: 'Loading users', isLiveRegion: true),
    );
    handle.dispose();
  });

  testWidgets(
    'GivenALoadingStateWithoutLabel_WhenRendered_ThenOnlyTheIndicator',
    (t) async {
      sizeWindow(t, 400);

      await pumpBody(t, const BifrostLoadingState());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(Text), findsNothing);
    },
  );

  testWidgets('GivenEachStateAtDoubleText_WhenRendered_ThenNoOverflow', (
    t,
  ) async {
    sizeWindow(t, 360);
    final views = <Widget>[
      BifrostEmptyState(
        title: _long,
        message: _long,
        icon: Icons.inbox,
        action: FilledButton(onPressed: () {}, child: const Text(_long)),
      ),
      const BifrostLoadingState(label: _long),
      BifrostErrorState(title: _long, message: _long, onRetry: () {}),
    ];

    for (final view in views) {
      await pumpBody(t, SingleChildScrollView(child: view), textScale: 2);

      expect(t.takeException(), isNull);
    }
  });

  testWidgets('GivenTheStateViews_WhenChecked_ThenContrastAndTargetsPass', (
    t,
  ) async {
    for (final theme in [lightTheme(), darkTheme()]) {
      sizeWindow(t, 400);
      final handle = t.ensureSemantics();

      await pumpBody(
        t,
        Column(
          children: [
            BifrostEmptyState(
              title: 'No users',
              message: 'Invite someone',
              icon: Icons.person_outline,
              action: FilledButton(onPressed: () {}, child: const Text('Add')),
            ),
            const BifrostLoadingState(label: 'Loading'),
            BifrostErrorState(
              title: 'Failed',
              message: 'Try later',
              onRetry: () {},
            ),
          ],
        ),
        theme: theme,
      );

      await expectLater(t, meetsGuideline(textContrastGuideline));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    }
  });
}
