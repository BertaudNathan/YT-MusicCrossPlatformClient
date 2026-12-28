import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/domain/kept_library.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';

/// Bibliothèque dans la base chiffrée de l'espace du compte (ADR 0006) :
/// retrouvée après une relance, même sans réseau, effacée avec l'espace,
/// invisible des autres comptes. Les playlists ouvertes qui n'y sont plus
/// sont oubliées avec elle.
final class DriftKeptLibrary implements KeptLibrary {
  const new(this._db);

  /// Réglage de l'espace : fin de la dernière synchronisation réussie.
  static const syncedAtSetting = 'library_synced_at';

  final SpaceDatabase _db;

  @override
  Stream<Library?> watch() => _db
      .customSelect(
        'SELECT value FROM space_settings WHERE name = ?',
        variables: [Variable.withString(syncedAtSetting)],
        // Toute écriture dans la bibliothèque la fait relire.
        readsFrom: {
          _db.spaceSettings,
          _db.libraryPlaylistEntries,
          _db.likedTrackEntries,
        },
      )
      .watchSingleOrNull()
      .asyncMap(
        (row) => _read(DateTime.tryParse(row?.read<String>('value') ?? '')),
      );

  @override
  Future<void> keep(Library library) => _db.transaction(() async {
    await _db.delete(_db.libraryPlaylistEntries).go();
    await _db.delete(_db.likedTrackEntries).go();
    await _db.batch((batch) {
      batch
        ..insertAll(_db.libraryPlaylistEntries, [
          for (final (index, playlist) in library.playlists.indexed)
            _playlistRow(index, playlist),
        ])
        ..insertAll(_db.likedTrackEntries, [
          for (final (index, track) in library.likedTracks.indexed)
            _likedRow(index, track),
        ]);
    });
    await _db.saveSetting(
      syncedAtSetting,
      library.syncedAt.toUtc().toIso8601String(),
    );
    await _forgetGonePlaylists();
  });

  /// Une playlist retirée du compte ne reste pas sur l'appareil (rgpd.md).
  Future<void> _forgetGonePlaylists() async {
    const gone =
        'WHERE playlist_id NOT IN (SELECT playlist_id FROM library_playlists)';
    // Les lecteurs de ces playlists sont prévenus de leur disparition.
    await _db.customUpdate(
      'DELETE FROM playlist_tracks $gone',
      updates: {_db.playlistTrackEntries},
      updateKind: UpdateKind.delete,
    );
    await _db.customUpdate(
      'DELETE FROM kept_playlists $gone',
      updates: {_db.keptPlaylistEntries},
      updateKind: UpdateKind.delete,
    );
    await _db.customUpdate(
      'DELETE FROM playlist_images $gone',
      updates: {_db.playlistImageEntries},
      updateKind: UpdateKind.delete,
    );
  }

  Future<Library?> _read(DateTime? syncedAt) async {
    if (syncedAt == null) return null;
    final playlists = await (_db.select(
      _db.libraryPlaylistEntries,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    final liked = await (_db.select(
      _db.likedTrackEntries,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    // Relue comme toute entrée externe : une ligne invalide est ignorée.
    return Library(
      syncedAt: syncedAt.toUtc(),
      playlists: [for (final row in playlists) ?_playlistOf(row)],
      likedTracks: [for (final row in liked) ?_likedOf(row)],
    );
  }

  static LibraryPlaylistEntriesCompanion _playlistRow(
    int position,
    LibraryPlaylist playlist,
  ) => LibraryPlaylistEntriesCompanion.insert(
    playlistId: playlist.id.value,
    position: position,
    title: playlist.title,
    trackCount: playlist.trackCount,
    visibility: playlist.visibility.name,
    artwork: Value(playlist.artwork?.uri.toString()),
  );

  static LikedTrackEntriesCompanion _likedRow(int position, LikedTrack track) =>
      LikedTrackEntriesCompanion.insert(
        videoId: track.id.value,
        position: position,
        title: track.title,
        artists: creditsJson(track.artists),
        album: Value(albumJson(track.album)),
        durationSeconds: Value(track.duration?.inSeconds),
        artwork: Value(track.artwork?.uri.toString()),
      );

  static LibraryPlaylist? _playlistOf(LibraryPlaylistRow row) =>
      libraryPlaylistOf(
        rawId: row.playlistId,
        title: row.title,
        trackCount: row.trackCount,
        visibility: row.visibility,
        artwork: row.artwork,
      );

  static LikedTrack? _likedOf(LikedTrackRow row) {
    final id = libraryIdOf(LibraryItemKind.track, row.videoId);
    if (id == null) return null;
    return LikedTrack(
      id: id,
      title: row.title,
      artists: artistsOf(row.artists),
      album: albumOf(row.album),
      duration: durationOf(row.durationSeconds),
      artwork: artworkOf(row.artwork),
    );
  }
}
