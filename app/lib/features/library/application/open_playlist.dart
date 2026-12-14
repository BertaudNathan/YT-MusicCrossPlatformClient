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
