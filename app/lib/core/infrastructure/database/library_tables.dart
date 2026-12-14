import 'package:drift/drift.dart';

/// Playlists du compte telles qu'à la dernière synchronisation
/// (US-LIBRARY-01), dans l'ordre donné par YouTube.
@DataClassName('LibraryPlaylistRow')
class LibraryPlaylistEntries extends Table {
  @override
  String get tableName => 'library_playlists';

  TextColumn get playlistId => text()();

  /// Rang dans la bibliothèque, à partir de 0.
  IntColumn get position => integer()();

  TextColumn get title => text()();

  IntColumn get trackCount => integer()();

  /// `public`, `unlisted` ou `private`.
  TextColumn get visibility => text()();

  TextColumn get artwork => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {playlistId};
}

/// Titres aimés du compte, du plus récent au plus ancien (US-LIBRARY-01).
@DataClassName('LikedTrackRow')
class LikedTrackEntries extends Table {
  @override
  String get tableName => 'liked_tracks';

  TextColumn get videoId => text()();

  /// Rang dans la bibliothèque, à partir de 0.
  IntColumn get position => integer()();

  TextColumn get title => text()();

  /// Artistes crédités, en JSON : `[{"name": …, "pageId": …}]`.
  TextColumn get artists => text()();

  IntColumn get durationSeconds => integer().nullable()();

  TextColumn get artwork => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {videoId};
}
