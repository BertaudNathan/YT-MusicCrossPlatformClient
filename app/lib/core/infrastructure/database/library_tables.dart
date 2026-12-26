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

  /// Album, en JSON comme un artiste ; absent pour un clip, ou tant que
  /// YouTube Music ne le connaît pas (ADR 0027).
  TextColumn get album => text().nullable()();

  IntColumn get durationSeconds => integer().nullable()();

  TextColumn get artwork => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {videoId};
}

/// Playlists ouvertes, telles qu'à leur dernière synchronisation
/// (US-PLAYLIST-06).
@DataClassName('KeptPlaylistRow')
class KeptPlaylistEntries extends Table {
  @override
  String get tableName => 'kept_playlists';

  TextColumn get playlistId => text()();

  TextColumn get title => text()();

  IntColumn get trackCount => integer()();

  /// `public`, `unlisted` ou `private`.
  TextColumn get visibility => text()();

  TextColumn get artwork => text().nullable()();

  /// Vide si elle n'en a pas ; `null` tant qu'elle n'est pas connue.
  TextColumn get description => text().nullable()();

  /// Fin de la dernière synchronisation réussie, ISO 8601 en UTC.
  TextColumn get syncedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {playlistId};
}

/// Titres des playlists ouvertes, dans leur ordre ; un titre peut y figurer
/// deux fois (US-PLAYLIST-06).
@DataClassName('PlaylistTrackRow')
class PlaylistTrackEntries extends Table {
  @override
  String get tableName => 'playlist_tracks';

  TextColumn get playlistId => text()();

  /// Rang dans la playlist, à partir de 0.
  IntColumn get position => integer()();

  TextColumn get videoId => text()();

  TextColumn get title => text()();

  /// Artistes crédités, en JSON : `[{"name": …, "pageId": …}]`.
  TextColumn get artists => text()();

  /// Album, en JSON comme un artiste ; absent pour un clip, ou tant que
  /// YouTube Music ne le connaît pas (ADR 0027).
  TextColumn get album => text().nullable()();

  IntColumn get durationSeconds => integer().nullable()();

  TextColumn get artwork => text().nullable()();

  /// Ligne dans la playlist du compte, qui distingue les copies d'un titre ;
  /// absente tant que YouTube ne l'a pas donnée (US-PLAYLIST-03).
  TextColumn get itemId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {playlistId, position};
}

/// Image choisie sur l'appareil pour une playlist du compte, gardée même si
/// YouTube ne la montre pas ou la refuse (US-PLAYLIST-01, ADR 0022).
@DataClassName('PlaylistImageRow')
class PlaylistImageEntries extends Table {
  @override
  String get tableName => 'playlist_images';

  TextColumn get playlistId => text()();

  /// PNG ou JPEG, sans métadonnées.
  BlobColumn get image => blob()();

  @override
  Set<Column<Object>> get primaryKey => {playlistId};
}
