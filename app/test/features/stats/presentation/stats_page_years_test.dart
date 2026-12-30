import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import 'stats_page_harness.dart';

void main() => group('StatsPage year', () {
  final last = thisYear - 1;

  testWidgets('should not offer a choice with a single year', (tester) async {
    await StatsPageHarness(events: [heardOf(1)]).pump(tester);

    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('should show the year chosen, then come back', (tester) async {
    await StatsPageHarness(
      events: [
        heardOf(1),
        heardOf(2, year: last, listened: const Duration(minutes: 50)),
      ],
    ).pump(tester);
    expect(find.text('3 minutes listened'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, '$last'));
    await tester.pumpAndSettle();

    expect(find.text('My statistics of $last'), findsOneWidget);
    expect(find.text('50 minutes listened'), findsOneWidget);
    await expectAccessible(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, '$thisYear'));
    await tester.pumpAndSettle();

    expect(find.text('3 minutes listened'), findsOneWidget);
  });

  testWidgets('should offer last year before the first listen of a new one', (
    tester,
  ) async {
    await StatsPageHarness(events: [heardOf(1, year: last)]).pump(tester);
    expect(find.text('Nothing listened to this year yet'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, '$last'));
    await tester.pumpAndSettle();

    expect(find.text('3 minutes listened'), findsOneWidget);
  });

  testWidgets('should not speak of the recording for a past year', (
    tester,
  ) async {
    await StatsPageHarness(
      allowed: false,
      events: [
        heardOf(1),
        heardOf(2, year: last),
      ],
    ).pump(tester);
    expect(find.textContaining('Recording is off'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, '$last'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Recording is off'), findsNothing);
  });

  testWidgets('should come back to this year when the other is erased', (
    tester,
  ) async {
    final page = StatsPageHarness(
      events: [
        heardOf(1),
        heardOf(2, year: last),
      ],
    );
    await page.pump(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, '$last'));
    await tester.pumpAndSettle();

    await page.listening.store.erase(ListensBefore(thisYear));
    await tester.pumpAndSettle();

    expect(find.text('My statistics of $thisYear'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('should offer the retrospective from December', (tester) async {
    final page = StatsPageHarness(
      events: [heardOf(1)],
      now: DateTime.utc(thisYear, 12, 15),
    );
    await page.pump(tester);
    await expectAccessible(tester);

    await tester.tap(find.text('My year in music'));

    expect(page.openedRetrospectives, [thisYear]);
  });

  testWidgets('should offer the one of a past year only before December', (
    tester,
  ) async {
    final page = StatsPageHarness(
      events: [
        heardOf(1),
        heardOf(2, year: last),
      ],
      now: DateTime.utc(thisYear, 6),
    );
    await page.pump(tester);
    expect(find.text('My year in music'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, '$last'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My year in music'));

    expect(page.openedRetrospectives, [last]);
  });
});
