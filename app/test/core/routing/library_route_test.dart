import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';

import '../../features/library/application/library_fakes.dart';
import '../../features/library/library_samples.dart';
import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

void main() {
  group('Library route', () {
    testWidgets('should keep the library for signed-in accounts', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(tester, container, AppRoutes.library);

      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should open the library from home', (tester) async {
      final container = await pumpApp(
        tester,
        Authenticated(_account),
        overrides: [
          libraryRepositoryProvider.overrideWithValue(
            FakeLibraryRepository(kept: sampleLibrary),
          ),
        ],
      );
      await openDeepLink(tester, container, AppRoutes.home);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Library'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.library);
      expect(find.text('Pour courir'), findsOneWidget);
    });
  });
}
