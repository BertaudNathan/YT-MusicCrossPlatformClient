import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';

import '../application/library_fakes.dart';
import '../library_samples.dart';
import 'playlist_page_harness.dart';

void main() {
  testWidgets('should open the album of a playlist track from its menu', (
    tester,
  ) async {
    final repository = FakePlaylistRepository(
      kept: [samplePlaylist],
      next: const Err(LibraryFailure.offline),
    );
    await PlaylistPageHarness(repository).pump(tester);

    await tester.tap(find.byTooltip('More actions for Get Lucky'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go to album'));
    await tester.pumpAndSettle();

    expect(find.text('MPREb_K8qWMWVqXGi'), findsOneWidget);
  });
}
