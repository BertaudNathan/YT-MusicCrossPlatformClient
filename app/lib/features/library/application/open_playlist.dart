import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_repository.dart';

/// Lit une playlist gardée sur l'appareil (US-PLAYLIST-06).
final class WatchPlaylist {
  const new(this._repository);

  final PlaylistRepository _repository;

  Stream<PlaylistDetails?> call(LibraryId id) => _repository.watch(id);
}

/// Met une playlist à jour depuis le compte (US-PLAYLIST-06).
final class SyncPlaylist {
  const new(this._repository);

  final PlaylistRepository _repository;

  Future<Result<PlaylistDetails, LibraryFailure>> call(LibraryId id) =>
      _repository.sync(id);
}

/// Vrai si une playlist peut s'ouvrir telle qu'elle est gardée : synchronisée
/// depuis moins de 24 heures (ADR 0025).
final class IsPlaylistRecent {
  const new(this._repository);

  static const _within = Duration(hours: 24);

  final PlaylistRepository _repository;

  Future<bool> call(LibraryId id) => _repository.isRecent(id, within: _within);
}
