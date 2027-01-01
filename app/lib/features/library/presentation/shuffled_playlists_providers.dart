import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/shuffled_playlists.dart';
import 'package:ytmusic_client/features/library/infrastructure/drift_shuffled_playlists.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_shuffled_playlists.dart';

/// Où sont gardés les choix : réglages de l'espace du compte, ou mémoire sans
/// espace (web).
final shuffledPlaylistsProvider = Provider<ShuffledPlaylists>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? MemoryShuffledPlaylists() : DriftShuffledPlaylists(db);
});

/// « Lire » lance-t-il cette playlist en aléatoire ?
final NotifierProviderFamily<PlaylistShuffleController, bool, LibraryId>
playlistShuffledProvider =
    NotifierProvider.family<PlaylistShuffleController, bool, LibraryId>(
      PlaylistShuffleController.new,
    );

/// Choix de lecture de la playlist [playlist], gardé à chaque changement.
class PlaylistShuffleController extends Notifier<bool> {
  new(this.playlist);

  final LibraryId playlist;

  // Un choix fait avant la lecture de celui enregistré l'emporte.
  bool _chosen = false;

  @override
  bool build() {
    _chosen = false;
    unawaited(_load(ref.watch(shuffledPlaylistsProvider)));
    return false;
  }

  /// Passe de l'ordre de la playlist à l'aléatoire, et inversement.
  void toggle() {
    _chosen = true;
    state = !state;
    unawaited(
      ref
          .read(shuffledPlaylistsProvider)
          .setShuffled(playlist, shuffled: state),
    );
  }

  Future<void> _load(ShuffledPlaylists store) async {
    final shuffled = await store.isShuffled(playlist);
    if (ref.mounted && !_chosen) state = shuffled;
  }
}
