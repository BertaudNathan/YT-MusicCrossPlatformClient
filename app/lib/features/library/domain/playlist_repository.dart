import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';

/// Playlists du compte, gardées dans son espace local (offline.md) :
/// l'interface les lit toujours sur l'appareil ; le réseau ne fait que les
/// synchroniser. Implémentées dans l'infrastructure.
abstract interface class PlaylistRepository {
  /// Playlist [id] gardée, puis chacune de ses nouvelles versions ; `null`
  /// tant qu'elle n'a pas été synchronisée sur cet appareil.
  Stream<PlaylistDetails?> watch(LibraryId id);

  /// Vrai si la playlist [id] est gardée depuis moins de [within] ; faux aussi
  /// pendant sa synchronisation.
  Future<bool> isRecent(LibraryId id, {required Duration within});

  /// Demande la playlist [id] au serveur et remplace celle gardée ; une
  /// synchronisation déjà en cours est partagée. Un échec
  /// la laisse inchangée, sauf une playlist qui n'existe plus : oubliée.
  Future<Result<PlaylistDetails, LibraryFailure>> sync(LibraryId id);
}
