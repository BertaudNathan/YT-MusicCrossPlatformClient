import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import 'retrospective_harness.dart';
import 'stats_page_harness.dart';

void main() {
  _cardTests();
  _stateTests();
  _accessibilityTests();
}

void _cardTests() => group('RetrospectivePage', () {
  testWidgets('should tell the year card after card', (tester) async {
    await RetrospectiveHarness().pump(tester);
    expect(find.text('My $thisYear in music'), findsOneWidget);
    expect(find.text('3 minutes listened'), findsOneWidget);
    expect(find.textContaining('Recorded since'), findsOneWidget);
    expect(find.text('1 of 4'), findsOneWidget);

    await nextCard(tester);
    expect(find.text('Top artists'), findsOneWidget);
    expect(find.text('Daft Punk'), findsOneWidget);
    expect(find.text('3 min'), findsOneWidget);

    await nextCard(tester);
    expect(find.text('Top tracks'), findsOneWidget);
    expect(find.text('Get Lucky'), findsOneWidget);
    expect(find.text('1 play'), findsOneWidget);

    await nextCard(tester);
    expect(find.text('4 of 4'), findsOneWidget);
    expect(find.text('3 minutes listened'), findsOneWidget);
    expect(find.text('1. Daft Punk'), findsOneWidget);
    expect(find.text('1. Get Lucky'), findsOneWidget);
  });

  testWidgets('should go back, and stop at both ends', (tester) async {
    await RetrospectiveHarness().pump(tester);
    await tester.tap(find.byTooltip('Previous card'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 4'), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      await nextCard(tester);
    }
    expect(find.text('4 of 4'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous card'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 4'), findsOneWidget);
  });

  testWidgets('should follow a swipe', (tester) async {
    await RetrospectiveHarness().pump(tester);

    await tester.fling(
      find.text('3 minutes listened'),
      const Offset(-200, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('2 of 4'), findsOneWidget);

    await tester.fling(find.text('Top artists'), const Offset(200, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('1 of 4'), findsOneWidget);
  });

  testWidgets('should never move on by itself', (tester) async {
    await RetrospectiveHarness().pump(tester);

    await tester.pump(const Duration(minutes: 1));

    expect(find.text('1 of 4'), findsOneWidget);
  });

  testWidgets('should say what is missing from the rankings', (tester) async {
    await RetrospectiveHarness(
      events: [heardOf(1, qualified: false, artists: const [])],
    ).pump(tester);

    await nextCard(tester);
    expect(find.textContaining('artists of your tracks'), findsOneWidget);
    await nextCard(tester);
    expect(find.textContaining('30 seconds'), findsOneWidget);
    await nextCard(tester);
    expect(find.text('Top artists'), findsNothing);
    expect(find.text('Top tracks'), findsNothing);
  });

  testWidgets('should say when the recording is off this year', (tester) async {
    await RetrospectiveHarness(allowed: false).pump(tester);

    expect(find.textContaining('Recording is off'), findsOneWidget);
  });

  testWidgets('should tell a past year at any time', (tester) async {
    await RetrospectiveHarness(
      allowed: false,
      year: thisYear - 1,
      now: DateTime.utc(thisYear, 3),
      events: [heardOf(1, year: thisYear - 1)],
    ).pump(tester);

    expect(find.text('My ${thisYear - 1} in music'), findsOneWidget);
    expect(find.textContaining('Recording is off'), findsNothing);
  });
});

void _stateTests() => group('RetrospectivePage state', () {
  testWidgets('should wait for December', (tester) async {
    final page = RetrospectiveHarness(now: DateTime.utc(thisYear, 11, 15));
    await page.pump(tester);
    expect(find.textContaining('from December 1, $thisYear'), findsOneWidget);
    expect(find.text('3 minutes listened'), findsNothing);

    await tester.tap(find.text('See the statistics'));

    expect(page.statsOpened, 1);
  });

  testWidgets('should say when nothing is known of the year', (tester) async {
    await RetrospectiveHarness(events: const []).pump(tester);

    expect(find.text('No listening kept for $thisYear'), findsOneWidget);
  });

  testWidgets('should wait while the space of the account opens', (
    tester,
  ) async {
    await RetrospectiveHarness(events: const [], opening: true).pump(tester);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('No listening kept'), findsNothing);
  });
});

void _accessibilityTests() => group('RetrospectivePage accessibility', () {
  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
    ('high contrast light', AppTheme.highContrastLight()),
    ('high contrast dark', AppTheme.highContrastDark()),
  ]) {
    testWidgets('should be accessible on every card in $name', (tester) async {
      await RetrospectiveHarness().pump(tester, theme: theme);

      for (var card = 1; card <= 4; card++) {
        expect(find.text('$card of 4'), findsOneWidget);
        await expectAccessible(tester);
        await nextCard(tester);
      }
    });
  }

  testWidgets('should announce the card shown', (tester) async {
    await RetrospectiveHarness().pump(tester);

    await nextCard(tester);

    expect(
      tester.getSemantics(find.text('2 of 4')),
      isSemantics(label: 'Card 2 of 4: Top artists', isLiveRegion: true),
    );
    expect(
      tester.getSemantics(find.text('Top artists')),
      isSemantics(isHeader: true),
    );
  });

  testWidgets('should fit a small screen with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await RetrospectiveHarness().pump(tester, locale: const Locale('fr'));

    for (var card = 1; card <= 4; card++) {
      expect(find.text('$card sur 4'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Carte suivante'));
      await tester.pumpAndSettle();
    }
  });
});
