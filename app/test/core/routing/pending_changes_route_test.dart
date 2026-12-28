import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';

import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

void main() {
  group('Pending changes route', () {
    testWidgets('should open for a signed-in account', (tester) async {
      final container = await pumpApp(tester, Authenticated(_account));

      await openDeepLink(tester, container, AppRoutes.pendingChanges);
      await tester.pumpAndSettle();

      expect(currentPath(container), AppRoutes.pendingChanges);
      expect(find.text('Changes to sync'), findsOneWidget);
    });

    testWidgets('should keep the page for signed-in accounts', (tester) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(tester, container, AppRoutes.pendingChanges);

      expect(currentPath(container), AppRoutes.welcome);
    });
  });
}
