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
  group('Queue route', () {
    testWidgets('should keep the queue for signed-in accounts', (tester) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(tester, container, AppRoutes.queue);

      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should open the queue from the mini player', (tester) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);
      await container.read(playerControllerProvider.notifier).playAll([
        trackOf('one'),
        trackOf('two'),
      ], 0);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Queue'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.queue);
      expect(find.text('Next up'), findsOneWidget);
      // Déjà sur la file : le mini-lecteur ne la propose plus.
      expect(find.byTooltip('Queue'), findsNothing);
    });
  });
}
