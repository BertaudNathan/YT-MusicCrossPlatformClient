import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/domain/kept_library.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';

/// Bibliothèque dans la base chiffrée de l'espace du compte (ADR 0006) :
/// retrouvée après une relance, même sans réseau, effacée avec l'espace,
/// invisible des autres comptes.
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
  });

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
        artists: jsonEncode([
          for (final artist in track.artists)
            {'name': artist.name, 'pageId': artist.pageId},
        ]),
        durationSeconds: Value(track.duration?.inSeconds),
        artwork: Value(track.artwork?.uri.toString()),
      );

  static LibraryPlaylist? _playlistOf(LibraryPlaylistRow row) {
    final id = _idOf(LibraryItemKind.playlist, row.playlistId);
    final visibility = PlaylistVisibility.values.asNameMap()[row.visibility];
    if (id == null || visibility == null || row.trackCount < 0) return null;
    return LibraryPlaylist(
      id: id,
      title: row.title,
      trackCount: row.trackCount,
      visibility: visibility,
      artwork: ArtworkUrl.parse(row.artwork),
    );
  }

  static LikedTrack? _likedOf(LikedTrackRow row) {
    final id = _idOf(LibraryItemKind.track, row.videoId);
    if (id == null) return null;
    final seconds = row.durationSeconds;
    return LikedTrack(
      id: id,
      title: row.title,
      artists: _creditsOf(row.artists),
      duration: seconds == null || seconds < 0
          ? null
          : Duration(seconds: seconds),
      artwork: ArtworkUrl.parse(row.artwork),
    );
  }

  static LibraryId? _idOf(LibraryItemKind kind, String raw) =>
      LibraryId.create(kind, raw).fold((id) => id, (_) => null);

  static List<Credit> _creditsOf(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return const [];
    }
    return [
      if (decoded is List<Object?>)
        for (final credit in decoded)
          if (credit case {'name': final String name} when name.isNotEmpty)
            Credit(
              name,
              pageId: switch (credit['pageId']) {
                final String id => id,
                _ => null,
              },
            ),
    ];
  }
}
