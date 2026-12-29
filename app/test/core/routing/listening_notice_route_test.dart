import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';

import '../../features/stats/presentation/listening_widgets_harness.dart';
import '../../features/stats/stats_fakes.dart';
import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

void main() {
  testWidgets('should inform a new account, then open what it asked for', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      Authenticated(_account),
      overrides: [
        listeningConsentStoreProvider.overrideWithValue(
          FakeListeningConsentStore(),
        ),
      ],
    );
    await openDeepLink(tester, container, AppRoutes.settings);
    await tester.pumpAndSettle();
    expect(find.text('Record my history'), findsOneWidget);

    await tapVisible(tester, 'Privacy policy');
    await tester.pumpAndSettle();
    expect(visiblePath(container), AppRoutes.privacyPolicy);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tapVisible(tester, 'Record my history');
    await tester.pumpAndSettle();

    expect(visiblePath(container), AppRoutes.settings);
    expect(find.text('Record my history'), findsNothing);
    await tester.scrollUntilVisible(find.text('Listening history'), 200);
  });
}
