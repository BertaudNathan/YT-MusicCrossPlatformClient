import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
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
  group('Playlist route', () {
    testWidgets('should keep playlists for signed-in accounts', (tester) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(
        tester,
        container,
        AppRoutes.playlistOf('PLGfGJFH5ltY8'),
      );

      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should open a playlist from the library', (tester) async {
      final container = await pumpApp(
        tester,
        Authenticated(_account),
        overrides: [
          libraryRepositoryProvider.overrideWithValue(
            FakeLibraryRepository(kept: sampleLibrary),
          ),
          playlistRepositoryProvider.overrideWithValue(
            FakePlaylistRepository(
              kept: [samplePlaylist],
              next: const Err(LibraryFailure.offline),
            ),
          ),
        ],
      );
      await openDeepLink(tester, container, AppRoutes.library);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pour courir'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.playlistOf('PLGfGJFH5ltY8'));
      expect(find.text('Get Lucky'), findsOneWidget);
    });

    testWidgets('should not open a playlist from a malformed link', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));

      await openDeepLink(tester, container, '/playlists/bad%20id!');
      await tester.pumpAndSettle();

      expect(find.text('This playlist no longer exists.'), findsOneWidget);
    });
  });
}
