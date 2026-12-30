import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';

import '../../features/stats/stats_fakes.dart';
import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

void main() {
  group('Listening history route', () {
    testWidgets('should keep the history for signed-in accounts', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(tester, container, AppRoutes.listeningHistory);

      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should open from the settings', (tester) async {
      final container = await pumpApp(
        tester,
        Authenticated(_account),
        overrides: [
          listeningConsentStoreProvider.overrideWithValue(
            FakeListeningConsentStore(false),
          ),
        ],
      );
      await openDeepLink(tester, container, AppRoutes.settings);
      await tester.pumpAndSettle();

      final tile = find.text('My listens');
      await tester.scrollUntilVisible(tile, 300);
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.listeningHistory);
    });
  });
}
