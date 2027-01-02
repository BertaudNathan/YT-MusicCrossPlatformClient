import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/infrastructure/database/download_lyrics_table.dart';
import 'package:ytmusic_client/core/infrastructure/database/download_tables.dart';
import 'package:ytmusic_client/core/infrastructure/database/kept_catalog_pages_table.dart';
import 'package:ytmusic_client/core/infrastructure/database/kept_search_results_table.dart';
import 'package:ytmusic_client/core/infrastructure/database/library_tables.dart';
import 'package:ytmusic_client/core/infrastructure/database/listening_events_table.dart';
import 'package:ytmusic_client/core/infrastructure/database/pending_changes_table.dart';
import 'package:ytmusic_client/core/infrastructure/database/recent_searches_table.dart';
import 'package:ytmusic_client/core/infrastructure/database/saved_items_table.dart';

export 'package:ytmusic_client/core/infrastructure/database/download_lyrics_table.dart';
export 'package:ytmusic_client/core/infrastructure/database/download_tables.dart';
export 'package:ytmusic_client/core/infrastructure/database/kept_catalog_pages_table.dart';
export 'package:ytmusic_client/core/infrastructure/database/kept_search_results_table.dart';
export 'package:ytmusic_client/core/infrastructure/database/library_tables.dart';
export 'package:ytmusic_client/core/infrastructure/database/listening_events_table.dart';
export 'package:ytmusic_client/core/infrastructure/database/pending_changes_table.dart';
export 'package:ytmusic_client/core/infrastructure/database/recent_searches_table.dart';
export 'package:ytmusic_client/core/infrastructure/database/saved_items_table.dart';

part 'space_database.g.dart';

/// Réglages propres à l'espace (date de dernière ouverture, pour la durée de
/// conservation ; rgpd.md).
@DataClassName('SpaceSetting')
class SpaceSettings extends Table {
  TextColumn get name => text()();

  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {name};
}

/// Base locale d'un espace de compte, chiffrée (ADR 0006). Chaque feature qui
/// persiste des données y ajoute ses tables.
@DriftDatabase(
  tables: [
    SpaceSettings,
    RecentSearchEntries,
    KeptSearchResultEntries,
    KeptCatalogPageEntries,
    LibraryPlaylistEntries,
    LikedTrackEntries,
    KeptPlaylistEntries,
    PlaylistTrackEntries,
    PendingChangeEntries,
    PlaylistImageEntries,
    SavedItemEntries,
    DownloadEntries,
    DownloadArtworkEntries,
    DownloadLyricsEntries,
    ListeningEventEntries,
  ],
)
class SpaceDatabase extends _$SpaceDatabase {
  /// Ouvre la base sur [e] (fichier chiffré, ou mémoire en test).
  new(super.e);

  @override
  int get schemaVersion => 16;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      await _createOlderTables(m, from);
      await _extend(m, from);
    },
  );

  /// Versions 2 à 6.
  Future<void> _createOlderTables(Migrator m, int from) async {
    // Version 2 : recherches récentes (US-SEARCH-01).
    if (from < 2) await m.createTable(recentSearchEntries);
    // Version 3 : résultats des recherches récentes, gardés 30 minutes.
    if (from < 3) await m.createTable(keptSearchResultEntries);
    // Version 4 : 10 dernières pages album, artiste et playlist.
    if (from < 4) await m.createTable(keptCatalogPageEntries);
    // Version 5 : bibliothèque du compte (US-LIBRARY-01).
    if (from < 5) {
      await m.createTable(libraryPlaylistEntries);
      await m.createTable(likedTrackEntries);
    }
    // Version 6 : playlists ouvertes (US-PLAYLIST-06).
    if (from < 6) {
      await m.createTable(keptPlaylistEntries);
      await m.createTable(playlistTrackEntries);
    }
  }

  /// Versions 7 et suivantes.
  Future<void> _extend(Migrator m, int from) async {
    // Version 7 : file d'envoi des modifications (outbox, US-LIBRARY-02).
    if (from < 7) await m.createTable(pendingChangeEntries);
    // Version 8 : images des playlists choisies sur l'appareil.
    if (from < 8) await m.createTable(playlistImageEntries);
    // Version 9 : description des playlists ouvertes (US-PLAYLIST-04) ;
    // la table créée juste au-dessus l'a déjà.
    if (from >= 6 && from < 9) {
      await m.addColumn(keptPlaylistEntries, keptPlaylistEntries.description);
    }
    // Version 10 : lignes des titres d'une playlist (US-PLAYLIST-03).
    if (from >= 6 && from < 10) {
      await m.addColumn(playlistTrackEntries, playlistTrackEntries.itemId);
    }
    // Version 11 : albums et artistes enregistrés (US-LIBRARY-03).
    if (from < 11) await m.createTable(savedItemEntries);
    await _creditAlbums(m, from);
    // Version 13 : téléchargements (US-OFFLINE-02).
    if (from < 13) {
      await m.createTable(downloadEntries);
      await m.createTable(downloadArtworkEntries);
    }
    // Version 14 : dernière lecture des téléchargements (US-OFFLINE-04).
    if (from == 13) {
      await m.addColumn(downloadEntries, downloadEntries.playedAt);
    }
    // Version 15 : historique d'écoute (US-STATS-02).
    if (from < 15) await m.createTable(listeningEventEntries);
    // Version 16 : paroles des titres téléchargés (US-LYRICS-03).
    if (from < 16) await m.createTable(downloadLyricsEntries);
  }

  /// Version 12 : album des titres aimés et des titres de playlist (ADR 0027) ;
  /// les tables créées par les versions 5 et 6 ci-dessus l'ont déjà.
  Future<void> _creditAlbums(Migrator m, int from) async {
    if (from >= 5 && from < 12) {
      await m.addColumn(likedTrackEntries, likedTrackEntries.album);
    }
    if (from >= 6 && from < 12) {
      await m.addColumn(playlistTrackEntries, playlistTrackEntries.album);
    }
  }

  Future<void>? _closing;

  /// Ferme la base une seule fois, quel que soit le nombre d'appels :
  /// l'effacement d'un espace et sa fermeture à la déconnexion se croisent.
  @override
  Future<void> close() => _closing ??= super.close();

  /// Note l'ouverture de l'espace à [now] : première écriture, qui confirme
  /// aussi que la clé ouvre bien la base.
  Future<void> markOpened(DateTime now) =>
      saveSetting(_lastOpenedAt, now.toUtc().toIso8601String());

  /// Dernière ouverture notée, ou `null` pour un espace neuf.
  Future<DateTime?> lastOpenedAt() async {
    final value = await setting(_lastOpenedAt);
    return value == null ? null : DateTime.parse(value);
  }

  /// Réglage [name] de l'espace, ou `null` s'il n'a jamais été enregistré.
  Future<String?> setting(String name) async {
    final row = await (select(
      spaceSettings,
    )..where((setting) => setting.name.equals(name))).getSingleOrNull();
    return row?.value;
  }

  /// Enregistre le réglage [name].
  Future<void> saveSetting(String name, String value) => into(spaceSettings)
      .insertOnConflictUpdate(
        SpaceSettingsCompanion.insert(name: name, value: value),
      );

  /// Oublie le réglage [name].
  Future<void> removeSetting(String name) => (delete(
    spaceSettings,
  )..where((setting) => setting.name.equals(name))).go();

  static const _lastOpenedAt = 'last_opened_at';
}
