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
  group('Settings route', () {
    testWidgets('should keep the settings for signed-in accounts', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(tester, container, AppRoutes.settings);

      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should open the settings from home', (tester) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.settings);
    });

    testWidgets('should switch the whole app to the chosen language', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.settings);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Français'));
      await tester.pumpAndSettle();

      expect(find.text('Paramètres'), findsOneWidget);
      expect(find.text('Langue du système'), findsOneWidget);
    });
  });
}
