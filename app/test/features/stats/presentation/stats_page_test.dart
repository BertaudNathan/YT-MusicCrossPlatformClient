import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/ui/contrast.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import 'stats_page_harness.dart';

void main() {
  _statsTests();
  _stateTests();
  _accessibilityTests();
}

void _statsTests() => group('StatsPage', () {
  testWidgets('should show the year so far', (tester) async {
    await StatsPageHarness(
      events: [
        heardOf(1, listened: const Duration(minutes: 1234)),
        heardOf(2),
      ],
    ).pump(tester);

    expect(find.text('My statistics of $thisYear'), findsOneWidget);
    expect(find.text('1,237 minutes listened'), findsOneWidget);
    expect(find.text('Recorded since January 1, $thisYear'), findsOneWidget);
    expect(find.text('Daft Punk'), findsNWidgets(2));
    expect(find.text('1,237 min'), findsOneWidget);
    expect(find.text('Get Lucky'), findsOneWidget);
    expect(find.text('2 plays'), findsOneWidget);
  });

  testWidgets('should follow what is being listened to', (tester) async {
    final page = StatsPageHarness(events: [heardOf(1)]);
    await page.pump(tester);

    await page.listening.store.save(heardOf(2));
    await tester.pumpAndSettle();

    expect(find.text('6 minutes listened'), findsOneWidget);
  });

  testWidgets('should open the page of an artist', (tester) async {
    final page = StatsPageHarness(events: [heardOf(1)]);
    await page.pump(tester);

    await tester.tap(find.text('Daft Punk').first);

    expect(page.openedArtists, ['UCRr1xG_2WIDs18a6cIiCxeA']);
  });

  testWidgets('should not offer a page that is not known', (tester) async {
    final page = StatsPageHarness(
      events: [
        heardOf(1, artists: const [Credit('Air')]),
      ],
    );
    await page.pump(tester);

    await tester.tap(find.text('Air').first);

    expect(page.openedArtists, isEmpty);
  });

  testWidgets('should explain why no track is ranked yet', (tester) async {
    await StatsPageHarness(
      events: [
        heardOf(1, listened: const Duration(seconds: 9), qualified: false),
      ],
    ).pump(tester);

    expect(find.text('0 minutes listened'), findsOneWidget);
    expect(find.text('Less than a minute'), findsOneWidget);
    expect(find.textContaining('after 30 seconds'), findsOneWidget);
  });

  testWidgets('should speak French to a French reader', (tester) async {
    await StatsPageHarness(
      events: [heardOf(1, listened: const Duration(minutes: 1))],
    ).pump(tester, locale: const Locale('fr'));

    expect(find.text('1 minute écoutée'), findsOneWidget);
    expect(
      find.text('Enregistré depuis le 1 janvier $thisYear'),
      findsOneWidget,
    );
    expect(find.text('1 écoute'), findsOneWidget);
  });
});

void _stateTests() => group('StatsPage state', () {
  testWidgets('should invite to listen when nothing is known', (tester) async {
    await StatsPageHarness(events: const []).pump(tester);

    expect(find.text('Nothing listened to this year yet'), findsOneWidget);
  });

  testWidgets('should lead to the settings when recording is off', (
    tester,
  ) async {
    final page = StatsPageHarness(allowed: false, events: const []);
    await page.pump(tester);

    await tester.tap(find.text('Open the settings'));

    expect(page.settings, 1);
  });

  testWidgets('should say that new listens do not count when off', (
    tester,
  ) async {
    await StatsPageHarness(allowed: false, events: [heardOf(1)]).pump(tester);

    expect(find.text('3 minutes listened'), findsOneWidget);
    expect(find.textContaining('Recording is off'), findsOneWidget);
  });

  testWidgets('should wait while the space of the account opens', (
    tester,
  ) async {
    await StatsPageHarness(
      space: false,
      opening: true,
      events: const [],
    ).pump(tester);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('not available here'), findsNothing);
  });

  testWidgets('should say when the device keeps no history', (tester) async {
    await StatsPageHarness(space: false, events: const []).pump(tester);

    expect(find.textContaining('not available here'), findsOneWidget);
  });
});

void _accessibilityTests() => group('StatsPage accessibility', () {
  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should be accessible in $name', (tester) async {
      await StatsPageHarness(events: [heardOf(1)]).pump(tester, theme: theme);

      await expectAccessible(tester);
    });
  }

  testWidgets('should tell the bar from its track', (tester) async {
    await StatsPageHarness(events: [heardOf(1)]).pump(tester);

    final bar = find.byType(LinearProgressIndicator).first;
    final colors = Theme.of(tester.element(bar)).colorScheme;
    final track = tester.widget<LinearProgressIndicator>(bar).backgroundColor;

    expect(track, isNotNull);
    expect(contrastRatio(colors.primary, track!), greaterThanOrEqualTo(3));
  });

  testWidgets('should read each rank as a whole, without the bar', (
    tester,
  ) async {
    await StatsPageHarness(events: [heardOf(1)]).pump(tester);

    expect(
      tester.getSemantics(find.text('Get Lucky')),
      isSemantics(label: '1\nGet Lucky\nDaft Punk\n1 play'),
    );
  });

  testWidgets('should fit a small screen with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await StatsPageHarness(events: [heardOf(1)])
        .pump(tester, locale: const Locale('fr'));

    expect(tester.takeException(), isNull);
  });
});
