import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';

import 'search_page_harness.dart';

void main() {
  group('Queue actions on search results', () {
    testWidgets('should play a track next from its menu', (tester) async {
      final page = SearchPageHarness();
      await page.pump(tester);
      await searchFor(tester, 'daft punk');
      await tester.tap(find.text('Instant Crush'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More actions for Digital Love'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play next'));
      await tester.pumpAndSettle();

      final state = page.container(tester).read(playerControllerProvider);
      expect(state.queue?.tracks.map((t) => t.title), [
        'Instant Crush',
        'Digital Love',
        'Digital Love',
      ]);
      expect(find.text('Digital Love will play next'), findsOneWidget);
    });

    testWidgets('should add a track to the queue from its menu', (
      tester,
    ) async {
      final page = SearchPageHarness();
      await page.pump(tester);
      await searchFor(tester, 'daft punk');

      await tester.tap(find.byTooltip('More actions for Instant Crush'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to queue'));
      await tester.pumpAndSettle();

      final state = page.container(tester).read(playerControllerProvider);
      // Rien ne jouait : le titre ajouté démarre.
      expect(state.track?.title, 'Instant Crush');
      expect(find.text('Instant Crush added to the queue'), findsOneWidget);
    });

    testWidgets('should offer queue actions on tracks only', (tester) async {
      final page = SearchPageHarness();
      await page.pump(tester);
      await searchFor(tester, 'daft punk');

      expect(find.byTooltip('More actions for Instant Crush'), findsOneWidget);
      expect(find.byTooltip('More actions for Daft Punk'), findsNothing);
    });
  });
}
