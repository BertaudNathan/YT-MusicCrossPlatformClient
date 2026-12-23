import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlist_images.dart';

import 'kept_playlist_images_contract.dart';

void main() {
  group('MemoryKeptPlaylistImages', () {
    keptPlaylistImagesContract(() async => MemoryKeptPlaylistImages());
  });
}
