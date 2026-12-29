import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/routing/app_router.dart';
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
  group('Statistics route', () {
    testWidgets('should keep the statistics for signed-in accounts', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(tester, container, AppRoutes.stats);

      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should open from the bottom of the settings only', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);
      await tester.pumpAndSettle();
      expect(find.textContaining('tatistics'), findsNothing);

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final button = find.text('See the statistics');
      await tester.scrollUntilVisible(button, 300);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.stats);
    });

    testWidgets('should go back to the settings it was opened from', (
      tester,
    ) async {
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
      unawaited(container.read(appRouterProvider).push(AppRoutes.stats));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open the settings'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.settings);
      expect(container.read(appRouterProvider).canPop(), isFalse);
    });

    testWidgets('should open the settings after a deep link', (tester) async {
      final container = await pumpApp(
        tester,
        Authenticated(_account),
        overrides: [
          listeningConsentStoreProvider.overrideWithValue(
            FakeListeningConsentStore(false),
          ),
        ],
      );
      await openDeepLink(tester, container, AppRoutes.stats);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open the settings'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.settings);
    });
  });
}
