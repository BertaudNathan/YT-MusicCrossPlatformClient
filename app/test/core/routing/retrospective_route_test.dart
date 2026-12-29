import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/stats/infrastructure/memory_listening_store.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';

import '../../features/stats/stats_fakes.dart';
import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

void main() {
  group('Retrospective route', () {
    testWidgets('should keep the retrospective for signed-in accounts', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(tester, container, AppRoutes.retrospectiveOf(2026));

      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should lead to the statistics when the year is not one', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));

      for (final year in ['abc', '-5', '0x7EA', '99999']) {
        await openDeepLink(tester, container, '/stats/$year/retrospective');
        await tester.pumpAndSettle();

        expect(visiblePath(container), AppRoutes.stats, reason: year);
      }
    });

    testWidgets('should open from the statistics, then come back', (
      tester,
    ) async {
      final store = MemoryListeningStore();
      await store.save(listeningOf(1, startedAt: DateTime.utc(2026, 6)));
      final container = await pumpApp(
        tester,
        Authenticated(_account),
        overrides: [
          listeningStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(
            FixedClock(DateTime.utc(2026, 12, 15)),
          ),
        ],
      );
      await openDeepLink(tester, container, AppRoutes.stats);
      await tester.pumpAndSettle();

      await tester.tap(find.text('My year in music'));
      await tester.pumpAndSettle();
      expect(visiblePath(container), AppRoutes.retrospectiveOf(2026));
      expect(find.text('My 2026 in music'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(visiblePath(container), AppRoutes.stats);
    });
  });
}
