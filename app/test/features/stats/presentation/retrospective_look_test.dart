import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/features/stats/presentation/retrospective_cards.dart';

import 'retrospective_harness.dart';
import 'stats_page_harness.dart';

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
    double leftOf(RetrospectiveCard card) => tester
        .getTopLeft(
          find.byWidgetPredicate(
            (w) => w is RetrospectiveCardView && w.card == card,
          ),
        )
        .dx;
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
