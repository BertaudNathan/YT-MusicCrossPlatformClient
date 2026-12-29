import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/presentation/retrospective_page.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../stats_fakes.dart';
import 'listening_widgets_harness.dart';
import 'stats_page_harness.dart';

final class _Page {
  new({
    List<ListeningEvent>? events,
    bool? allowed = true,
    DateTime? now,
    bool opening = false,
    this.year,
  }) : listening = ListeningWidget(
         FakeListeningConsentStore(allowed),
         events: events ?? [heardOf(1)],
         now: now ?? DateTime.utc(thisYear, 12, 15),
         opening: opening,
       );

  final ListeningWidget listening;
  final int? year;
  int statsOpened = 0;

  Future<void> pump(
    WidgetTester tester, {
    ThemeData? theme,
    Locale locale = const Locale('en'),
  }) => listening.pump(
    tester,
    RetrospectivePage(year: year ?? thisYear, onOpenStats: () => statsOpened++),
    theme: theme,
    locale: locale,
  );
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Next card'));
  await tester.pumpAndSettle();
}

void main() {
  _cardTests();
  _stateTests();
  _accessibilityTests();
}

void _cardTests() => group('RetrospectivePage', () {
  testWidgets('should tell the year card after card', (tester) async {
    await _Page().pump(tester);
    expect(find.text('My $thisYear in music'), findsOneWidget);
    expect(find.text('3 minutes listened'), findsOneWidget);
    expect(find.textContaining('Recorded since'), findsOneWidget);
    expect(find.text('1 of 4'), findsOneWidget);

    await _next(tester);
    expect(find.text('Top artists'), findsOneWidget);
    expect(find.text('Daft Punk'), findsOneWidget);
    expect(find.text('3 min'), findsOneWidget);

    await _next(tester);
    expect(find.text('Top tracks'), findsOneWidget);
    expect(find.text('Get Lucky'), findsOneWidget);
    expect(find.text('1 play'), findsOneWidget);

    await _next(tester);
    expect(find.text('4 of 4'), findsOneWidget);
    expect(find.text('3 minutes listened'), findsOneWidget);
    expect(find.text('1. Daft Punk'), findsOneWidget);
    expect(find.text('1. Get Lucky'), findsOneWidget);
  });

  testWidgets('should go back, and stop at both ends', (tester) async {
    await _Page().pump(tester);
    await tester.tap(find.byTooltip('Previous card'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 4'), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      await _next(tester);
    }
    expect(find.text('4 of 4'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous card'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 4'), findsOneWidget);
  });

  testWidgets('should follow a swipe', (tester) async {
    await _Page().pump(tester);

    await tester.drag(find.text('3 minutes listened'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 of 4'), findsOneWidget);

    await tester.drag(find.text('Top artists'), const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(find.text('1 of 4'), findsOneWidget);
  });

  testWidgets('should never move on by itself', (tester) async {
    await _Page().pump(tester);

    await tester.pump(const Duration(minutes: 1));

    expect(find.text('1 of 4'), findsOneWidget);
  });

  testWidgets('should say what is missing from the rankings', (tester) async {
    await _Page(events: [heardOf(1, qualified: false, artists: const [])])
        .pump(tester);

    await _next(tester);
    expect(find.textContaining('artists of your tracks'), findsOneWidget);
    await _next(tester);
    expect(find.textContaining('30 seconds'), findsOneWidget);
    await _next(tester);
    expect(find.text('Top artists'), findsNothing);
    expect(find.text('Top tracks'), findsNothing);
  });

  testWidgets('should say when the recording is off this year', (tester) async {
    await _Page(allowed: false).pump(tester);

    expect(find.textContaining('Recording is off'), findsOneWidget);
  });

  testWidgets('should tell a past year at any time', (tester) async {
    await _Page(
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
    final page = _Page(now: DateTime.utc(thisYear, 11, 15));
    await page.pump(tester);
    expect(find.textContaining('from December 1, $thisYear'), findsOneWidget);
    expect(find.text('3 minutes listened'), findsNothing);

    await tester.tap(find.text('See the statistics'));

    expect(page.statsOpened, 1);
  });

  testWidgets('should say when nothing is known of the year', (tester) async {
    await _Page(events: const []).pump(tester);

    expect(find.text('No listening kept for $thisYear'), findsOneWidget);
  });

  testWidgets('should wait while the space of the account opens', (
    tester,
  ) async {
    await _Page(events: const [], opening: true).pump(tester);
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
      await _Page().pump(tester, theme: theme);

      for (var card = 1; card <= 4; card++) {
        expect(find.text('$card of 4'), findsOneWidget);
        await expectAccessible(tester);
        await _next(tester);
      }
    });
  }

  testWidgets('should announce the card shown', (tester) async {
    await _Page().pump(tester);

    await _next(tester);

    expect(
      tester.getSemantics(find.text('2 of 4')),
      isSemantics(label: 'Card 2 of 4: Top artists', isLiveRegion: true),
    );
    expect(
      tester.getSemantics(find.text('Top artists')),
      isSemantics(isHeader: true),
    );
  });

  testWidgets('should change card at once without animations', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _Page().pump(tester);

    await tester.tap(find.byTooltip('Next card'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Top artists'), findsOneWidget);
    expect(find.text('3 minutes listened'), findsNothing);
  });

  testWidgets('should fit a small screen with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _Page().pump(tester, locale: const Locale('fr'));

    for (var card = 1; card <= 4; card++) {
      expect(find.text('$card sur 4'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Carte suivante'));
      await tester.pumpAndSettle();
    }
  });
});
