import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';

import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

const _offline =
    "You're offline. Only what's kept on this device is available.";

void main() {
  for (final path in [AppRoutes.home, AppRoutes.search, AppRoutes.library]) {
    testWidgets('should show the offline banner on $path', (tester) async {
      final container = await pumpApp(
        tester,
        Authenticated(_account),
        overrides: [
          connectivityStatusProvider.overrideWith(
            (ref) => Stream.value(ConnectivityStatus.offline),
          ),
        ],
      );

      await openDeepLink(tester, container, path);
      await tester.pumpAndSettle();

      expect(find.text(_offline), findsOneWidget);
    });
  }
}
