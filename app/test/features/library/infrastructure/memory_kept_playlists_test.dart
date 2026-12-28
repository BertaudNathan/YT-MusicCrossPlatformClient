import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlists.dart';

import 'kept_playlists_contract.dart';

void main() {
  group('MemoryKeptPlaylists', () {
    keptPlaylistsContract(() async => MemoryKeptPlaylists());
  });
}
