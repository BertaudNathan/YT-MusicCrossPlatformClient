import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_kept_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_kept_playlists.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_library_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_playlist_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlists.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_image_picker.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';

import '../../auth/presentation/space_switch_harness.dart';

void main() {
  group('keptLibraryProvider', () {
    test('should not use the last space while the next one opens', () async {
      final switching = SpaceSwitch();
      final container = ProviderContainer(overrides: switching.overrides);
      addTearDown(container.dispose);
      container.listen(keptLibraryProvider, (_, _) {});
      await pumpEventQueue();
      final before = container.read(keptLibraryProvider);

      switching.switchAccount(container);
      await pumpEventQueue();

      expect(before, isA<DriftKeptLibrary>());
      expect(container.read(keptLibraryProvider), isA<MemoryKeptLibrary>());
    });

    test('should sync the library of the signed-in account', () {
      final container = ProviderContainer(overrides: SpaceSwitch().overrides);
      addTearDown(container.dispose);

      expect(
        container.read(libraryRepositoryProvider),
        isA<HttpLibraryRepository>(),
      );
    });
  });

  group('keptPlaylistsProvider', () {
    test('should not use the last space while the next one opens', () async {
      final switching = SpaceSwitch();
      final container = ProviderContainer(overrides: switching.overrides);
      addTearDown(container.dispose);
      container.listen(keptPlaylistsProvider, (_, _) {});
      await pumpEventQueue();
      final before = container.read(keptPlaylistsProvider);

      switching.switchAccount(container);
      await pumpEventQueue();

      expect(before, isA<DriftKeptPlaylists>());
      expect(container.read(keptPlaylistsProvider), isA<MemoryKeptPlaylists>());
    });

    test('should sync the playlists of the signed-in account', () {
      final container = ProviderContainer(overrides: SpaceSwitch().overrides);
      addTearDown(container.dispose);

      expect(
        container.read(playlistRepositoryProvider),
        isA<HttpPlaylistRepository>(),
      );
    });
  });

  group('playlistImagePickerProvider', () {
    test('should choose the image in the gallery', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        container.read(playlistImagePickerProvider),
        isA<PlaylistImagePicker>(),
      );
    });
  });

  group('squareImageCropperProvider', () {
    test('should crop to the size YouTube shows', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final cropper = container.read(squareImageCropperProvider);

      expect(cropper.maxSide, 1200);
    });
  });
}
