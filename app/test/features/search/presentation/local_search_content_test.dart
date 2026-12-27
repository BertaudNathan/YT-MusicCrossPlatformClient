import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/saved_items.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/saved_items_providers.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/local_search_content.dart';

import '../../downloads/download_samples.dart' as downloads;
import '../../library/library_samples.dart';

final _album = SavedItem(
  id: libraryIdOf(LibraryItemKind.album, 'MPREb_K8qWMWVqXGi'),
  title: 'Random Access Memories',
  subtitle: 'Daft Punk',
  savedAt: syncedAt,
);
final _artist = SavedItem(
  id: libraryIdOf(LibraryItemKind.artist, 'UCRr1xG_2WIDs18a6cIiCxeA'),
  title: 'Daft Punk',
  savedAt: syncedAt,
);

Future<List<SearchResult>> _contentOf(ProviderContainer container) {
  container.listen(localSearchContentProvider, (_, _) {});
  return pumpEventQueue().then(
    (_) => container.read(localSearchContentProvider),
  );
}

void main() {
  test('should offer downloaded tracks first, then the library', () async {
    final container = ProviderContainer(
      overrides: [
        downloadsProvider.overrideWith(
          (ref) => Stream.value([
            downloads.downloadOf(downloads.giveLife),
            downloads.downloadOf(
              downloads.getLucky,
              status: DownloadStatus.done,
            ),
          ]),
        ),
        libraryProvider.overrideWith((ref) => Stream.value(sampleLibrary)),
        savedItemsProvider.overrideWith(
          (ref) => Stream.value([_album, _artist]),
        ),
      ],
    );
    addTearDown(container.dispose);

    final content = await _contentOf(container);

    expect(content.map((item) => (item.runtimeType, item.title)), [
      (TrackResult, 'Get Lucky'),
      (TrackResult, 'Get Lucky'),
      (TrackResult, 'Give Life Back to Music'),
      (PlaylistResult, 'Pour courir'),
      (PlaylistResult, 'Soirée'),
      (AlbumResult, 'Random Access Memories'),
      (ArtistResult, 'Daft Punk'),
    ]);
    expect((content[5] as AlbumResult).artists, ['Daft Punk']);
  });

  test('should offer nothing before anything is kept', () async {
    final container = ProviderContainer(
      overrides: [
        downloadsProvider.overrideWith((ref) => const Stream.empty()),
        libraryProvider.overrideWith((ref) => Stream.value(null)),
        savedItemsProvider.overrideWith((ref) => const Stream.empty()),
      ],
    );
    addTearDown(container.dispose);

    expect(await _contentOf(container), isEmpty);
  });
}
