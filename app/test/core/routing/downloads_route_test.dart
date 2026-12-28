import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_notice_providers.dart';

import '../../features/downloads/download_fakes.dart';
import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

void main() {
  group('Downloads route', () {
    testWidgets('should open for a signed-in account', (tester) async {
      final container = await pumpApp(tester, Authenticated(_account));

      await openDeepLink(tester, container, AppRoutes.downloads);
      await tester.pumpAndSettle();

      expect(currentPath(container), AppRoutes.downloads);
      expect(find.text('Downloads'), findsOneWidget);
    });

    testWidgets('should keep the page for signed-in accounts', (tester) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(tester, container, AppRoutes.downloads);

      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should open when the download notification is touched', (
      tester,
    ) async {
      final notifications = FakeNotifications();
      final container = await pumpApp(
        tester,
        Authenticated(_account),
        overrides: [
          downloadNotificationsProvider.overrideWithValue(notifications),
        ],
      );

      notifications.taps.add(null);
      await tester.pumpAndSettle();

      expect(currentPath(container), AppRoutes.downloads);
    });
  });
}
