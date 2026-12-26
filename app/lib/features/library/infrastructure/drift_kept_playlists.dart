import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlists.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';

/// Playlists ouvertes dans la base chiffrée de l'espace du compte
/// (ADR 0006) : retrouvées après une relance, même sans réseau, effacées
/// avec l'espace, invisibles des autres comptes.
final class DriftKeptPlaylists implements KeptPlaylists {
  const new(this._db);

  final SpaceDatabase _db;

  @override
  Stream<PlaylistDetails?> watch(LibraryId id) =>
      (_db.select(_db.keptPlaylistEntries)
            ..where((row) => row.playlistId.equals(id.value)))
          .watchSingleOrNull()
          .asyncMap(_read);

  @override
  Future<void> keep(PlaylistDetails details) => _db.transaction(() async {
    await _delete(details.playlist.id);
    final playlist = details.playlist;
    await _db.batch((batch) {
      batch
        ..insert(
          _db.keptPlaylistEntries,
          KeptPlaylistEntriesCompanion.insert(
            playlistId: playlist.id.value,
            title: playlist.title,
            description: Value(details.description),
            trackCount: playlist.trackCount,
            visibility: playlist.visibility.name,
            artwork: Value(playlist.artwork?.uri.toString()),
            syncedAt: details.syncedAt.toUtc().toIso8601String(),
          ),
        )
        ..insertAll(_db.playlistTrackEntries, [
          for (final (index, track) in details.tracks.indexed)
            _trackRow(playlist.id, index, track),
        ]);
    });
  });

  @override
  Future<void> forget(LibraryId id) => _db.transaction(() => _delete(id));

  Future<void> _delete(LibraryId id) async {
    await (_db.delete(
      _db.playlistTrackEntries,
    )..where((row) => row.playlistId.equals(id.value))).go();
    await (_db.delete(
      _db.keptPlaylistEntries,
    )..where((row) => row.playlistId.equals(id.value))).go();
  }

  Future<PlaylistDetails?> _read(KeptPlaylistRow? row) async {
    if (row == null) return null;
    final syncedAt = DateTime.tryParse(row.syncedAt);
    // Relue comme toute entrée externe : une ligne invalide est ignorée.
    final playlist = libraryPlaylistOf(
      rawId: row.playlistId,
      title: row.title,
      trackCount: row.trackCount,
      visibility: row.visibility,
      artwork: row.artwork,
    );
    if (syncedAt == null || playlist == null) return null;
    final tracks =
        await (_db.select(_db.playlistTrackEntries)
              ..where((track) => track.playlistId.equals(row.playlistId))
              ..orderBy([(track) => OrderingTerm.asc(track.position)]))
            .get();
    return PlaylistDetails(
      playlist: playlist,
      syncedAt: syncedAt.toUtc(),
      description: row.description,
      tracks: [for (final track in tracks) ?_trackOf(track)],
    );
  }

  static PlaylistTrackEntriesCompanion _trackRow(
    LibraryId playlistId,
    int position,
    PlaylistTrack track,
  ) => PlaylistTrackEntriesCompanion.insert(
    playlistId: playlistId.value,
    position: position,
    videoId: track.id.value,
    title: track.title,
    artists: creditsJson(track.artists),
    album: Value(albumJson(track.album)),
    durationSeconds: Value(track.duration?.inSeconds),
    artwork: Value(track.artwork?.uri.toString()),
    itemId: Value(track.rowId?.value),
  );

  static PlaylistTrack? _trackOf(PlaylistTrackRow row) {
    final id = libraryIdOf(LibraryItemKind.track, row.videoId);
    if (id == null) return null;
    return PlaylistTrack(
      id: id,
      title: row.title,
      artists: artistsOf(row.artists),
      album: albumOf(row.album),
      duration: durationOf(row.durationSeconds),
      artwork: artworkOf(row.artwork),
      rowId: playlistRowIdOf(row.itemId),
    );
  }
}
