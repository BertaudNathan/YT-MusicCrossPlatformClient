import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';

import '../../features/player/player_fakes.dart';
import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

void main() {
  group('Full player route', () {
    testWidgets('should keep the player for signed-in accounts', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(tester, container, AppRoutes.player);

      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should open from the mini player and minimize back', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);
      await container.read(playerControllerProvider.notifier).playAll([
        trackOf('one'),
        trackOf('two'),
      ], 0);
      await tester.pumpAndSettle();

      await tester.tap(find.text('one'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.player);
      // Le plein écran remplace le mini-lecteur : une seule fois le titre.
      expect(find.text('one'), findsOneWidget);

      await tester.tap(find.byTooltip('Minimize the player'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.home);
    });

    testWidgets('should open the queue from the full player', (tester) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);
      await container.read(playerControllerProvider.notifier).playAll([
        trackOf('one'),
      ], 0);
      await openDeepLink(tester, container, AppRoutes.player);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Queue'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.queue);
    });

    testWidgets('should say that nothing plays, and close to home', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.player);
      await tester.pumpAndSettle();

      expect(find.text('Nothing is playing'), findsOneWidget);

      await tester.tap(find.byTooltip('Minimize the player'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.home);
    });

    testWidgets('should meet accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);
      await container.read(playerControllerProvider.notifier).playAll([
        trackOf('one'),
      ], 0);
      await openDeepLink(tester, container, AppRoutes.player);
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}
