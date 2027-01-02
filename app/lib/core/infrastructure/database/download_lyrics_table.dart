import 'package:drift/drift.dart';

/// Paroles des titres téléchargés (US-LYRICS-03), oubliées avec eux.
@DataClassName('DownloadLyricsRow')
class DownloadLyricsEntries extends Table {
  @override
  String get tableName => 'download_lyrics';

  TextColumn get videoId => text()();

  /// Paroles, en JSON comme dans le contrat d'API ; `null` : le titre n'en a
  /// pas.
  TextColumn get lyrics => text().nullable()();

  /// Demande au serveur, ISO 8601 en UTC.
  TextColumn get askedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {videoId};
}
