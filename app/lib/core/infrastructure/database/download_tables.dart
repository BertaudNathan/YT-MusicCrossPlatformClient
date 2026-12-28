import 'package:drift/drift.dart';

/// Titres téléchargés ou à télécharger (US-OFFLINE-02), avec de quoi les
/// afficher sans rien demander au serveur. L'audio est dans un fichier
/// chiffré à part ; aucune adresse de flux n'est gardée (offline.md).
@DataClassName('DownloadRow')
class DownloadEntries extends Table {
  @override
  String get tableName => 'downloads';

  TextColumn get videoId => text()();

  TextColumn get title => text()();

  /// Artistes crédités, en JSON : `[{"name": …, "pageId": …}]`.
  TextColumn get artists => text()();

  /// Album, en JSON comme un artiste.
  TextColumn get album => text().nullable()();

  IntColumn get durationSeconds => integer().nullable()();

  TextColumn get artwork => text().nullable()();

  /// `waiting`, `done` ou `failed`.
  TextColumn get status => text()();

  /// Demande de téléchargement, ISO 8601 en UTC.
  TextColumn get requestedAt => text()();

  /// Dernière lecture depuis l'appareil, ISO 8601 en UTC.
  TextColumn get playedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {videoId};
}

/// Pochettes et photos des titres téléchargés : gardées tant qu'un
/// téléchargement les montre, contrairement au cache des pochettes, vidé à la
/// déconnexion.
@DataClassName('DownloadArtworkRow')
class DownloadArtworkEntries extends Table {
  @override
  String get tableName => 'download_artworks';

  TextColumn get uri => text()();

  BlobColumn get image => blob()();

  @override
  Set<Column<Object>> get primaryKey => {uri};
}
