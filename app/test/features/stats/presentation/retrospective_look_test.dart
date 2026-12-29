import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/presentation/retrospective_cards.dart';

import 'retrospective_harness.dart';
import 'stats_page_harness.dart';

/// Recherche d'images qui répond quand le test le décide.
final class _SlowFinder implements StatsArtworkFinder {
  final answer = Completer<StatsArtworks>();

  @override
  Future<StatsArtworks> of(YearlyStats stats) => answer.future;
}

/// Bord gauche de [card] à l'écran.
double _leftOf(WidgetTester tester, RetrospectiveCard card) => tester
    .getTopLeft(
      find.byWidgetPredicate(
        (w) => w is RetrospectiveCardView && w.card == card,
      ),
    )
    .dx;

void main() => group('RetrospectivePage images and motion', () {
  testWidgets('should show photos and covers on every card', (tester) async {
    await RetrospectiveHarness().pump(tester);
    expect(find.byType(ArtworkImage), findsOneWidget);

    await nextCard(tester);
    final photo = tester.widget<ArtworkImage>(find.byType(ArtworkImage));
    expect(photo.round, isTrue);
    expect(photo.uri?.host, 'i.ytimg.com');

    await nextCard(tester);
    final cover = tester.widget<ArtworkImage>(find.byType(ArtworkImage));
    expect(cover.round, isFalse);
    expect(cover.uri?.path, contains('5NV6Rdv1a3I'));

    await nextCard(tester);
    expect(find.byType(ArtworkImage), findsNWidgets(2));
  });

  testWidgets('should ask for no image before searching the device', (
    tester,
  ) async {
    final finder = _SlowFinder();
    final page = RetrospectiveHarness(finder: finder);
    int? early;
    // L'attente tourne sans fin : la recherche répond pendant qu'elle dure.
    Timer(const Duration(seconds: 1), () {
      early = find.byType(ArtworkImage).evaluate().length;
      finder.answer.complete(
        StatsArtworks(
          tracks: {
            heardOf(1).track.id: ArtworkUrl.parse(
              'https://lh3.googleusercontent.com/cover',
            )!,
          },
        ),
      );
    });
    await page.pump(tester);

    expect(early, 0);
    final cover = tester.widget<ArtworkImage>(find.byType(ArtworkImage));
    expect(cover.uri?.host, 'lh3.googleusercontent.com');
  });

  testWidgets('should do without the device when its search fails', (
    tester,
  ) async {
    final finder = _SlowFinder();
    finder.answer.future.ignore();
    finder.answer.completeError(StateError('closed'));
    await RetrospectiveHarness(finder: finder).pump(tester);

    final cover = tester.widget<ArtworkImage>(find.byType(ArtworkImage));
    expect(cover.uri?.host, 'i.ytimg.com');
  });

  testWidgets('should count the minutes up, read out whole', (tester) async {
    final page = RetrospectiveHarness(
      events: [heardOf(1, listened: const Duration(minutes: 500))],
    );
    await page.pump(tester);
    await nextCard(tester);
    await tester.tap(find.byTooltip('Previous card'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('500 minutes listened'), findsNothing);
    expect(find.bySemanticsLabel('500 minutes listened'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('500 minutes listened'), findsOneWidget);
  });

  testWidgets('should push the card away on the side it leaves', (
    tester,
  ) async {
    await RetrospectiveHarness().pump(tester);
    double leftOf(RetrospectiveCard card) => _leftOf(tester, card);
    final width = tester.getSize(find.byType(RetrospectiveCardView)).width;
    final start = leftOf(RetrospectiveCard.minutes);

    await tester.tap(find.byTooltip('Next card'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(leftOf(RetrospectiveCard.minutes), lessThan(start));
    expect(
      leftOf(RetrospectiveCard.artists) - leftOf(RetrospectiveCard.minutes),
      closeTo(width, 1),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Previous card'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(leftOf(RetrospectiveCard.artists), greaterThan(start));
    expect(leftOf(RetrospectiveCard.minutes), lessThan(start));
    await tester.pumpAndSettle();
  });

  testWidgets('should follow the finger, then go on without a jump', (
    tester,
  ) async {
    await RetrospectiveHarness().pump(tester);
    final width = tester.getSize(find.byType(RetrospectiveCardView)).width;
    var left = _leftOf(tester, RetrospectiveCard.minutes);
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(RetrospectiveCardView)),
    );
    for (var step = 0; step < 10; step++) {
      await finger.moveBy(
        Offset(-width / 15, 0),
        timeStamp: Duration(milliseconds: 16 * step),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    // La carte suivante suit déjà le doigt, bord à bord.
    expect(
      _leftOf(tester, RetrospectiveCard.artists) -
          _leftOf(tester, RetrospectiveCard.minutes),
      closeTo(width, 1),
    );
    expect(_leftOf(tester, RetrospectiveCard.minutes), lessThan(left));

    left = _leftOf(tester, RetrospectiveCard.artists);
    await finger.up(timeStamp: const Duration(milliseconds: 160));
    while (tester.hasRunningAnimations) {
      await tester.pump(const Duration(milliseconds: 16));
      final now = _leftOf(tester, RetrospectiveCard.artists);
      expect(now, lessThanOrEqualTo(left + 0.01));
      left = now;
    }

    expect(find.text('2 of 4'), findsOneWidget);
  });

  testWidgets('should come back when the finger does not go far', (
    tester,
  ) async {
    await RetrospectiveHarness().pump(tester);
    final start = _leftOf(tester, RetrospectiveCard.minutes);

    await tester.timedDrag(
      find.byType(RetrospectiveCardView),
      const Offset(-60, 0),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 of 4'), findsOneWidget);
    expect(_leftOf(tester, RetrospectiveCard.minutes), start);
  });

  testWidgets('should go on from the card a swipe is reaching', (tester) async {
    await RetrospectiveHarness().pump(tester);

    await tester.fling(
      find.byType(RetrospectiveCardView),
      const Offset(-300, 0),
      2000,
    );
    while (_leftOf(tester, RetrospectiveCard.artists) > 200) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump();
    await tester.tap(find.byTooltip('Next card'));
    await tester.pumpAndSettle();

    expect(find.text('3 of 4'), findsOneWidget);
    expect(find.text('Top tracks'), findsOneWidget);
  });

  testWidgets('should follow quick taps to the last card', (tester) async {
    await RetrospectiveHarness().pump(tester);

    for (var card = 2; card <= 4; card++) {
      await tester.tap(find.byTooltip('Next card'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('$card of 4'), findsOneWidget);
    }
    await tester.pumpAndSettle();

    expect(find.text('4 of 4'), findsOneWidget);
    expect(find.text('1. Get Lucky'), findsOneWidget);
  });

  testWidgets('should change card at once without animations', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await RetrospectiveHarness().pump(tester);

    await tester.tap(find.byTooltip('Next card'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Top artists'), findsOneWidget);
    expect(find.text('3 minutes listened'), findsNothing);
  });
});
