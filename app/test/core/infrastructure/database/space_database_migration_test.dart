import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';

/// Table des playlists ouvertes, telle que créée de la version 6 à la 8.
const _playlistTracksV6 =
    'CREATE TABLE playlist_tracks (playlist_id TEXT NOT NULL, '
    'position INTEGER NOT NULL, video_id TEXT NOT NULL, title TEXT NOT NULL, '
    'artists TEXT NOT NULL, duration_seconds INTEGER, artwork TEXT, '
    'PRIMARY KEY (playlist_id, position))';

const _keptPlaylistsV6 =
    'CREATE TABLE kept_playlists (playlist_id TEXT NOT NULL PRIMARY KEY, '
    'title TEXT NOT NULL, track_count INTEGER NOT NULL, '
    'visibility TEXT NOT NULL, artwork TEXT, synced_at TEXT NOT NULL)';

/// Table des titres aimés, telle que créée de la version 5 à la 11.
const _likedTracksV5 =
    'CREATE TABLE liked_tracks (video_id TEXT NOT NULL PRIMARY KEY, '
    'position INTEGER NOT NULL, title TEXT NOT NULL, artists TEXT NOT NULL, '
    'duration_seconds INTEGER, artwork TEXT)';

void main() {
  test('should add the recent searches to a version 1 space', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(
          'CREATE TABLE space_settings (name TEXT NOT NULL PRIMARY KEY, '
          'value TEXT NOT NULL)',
        )
        ..execute(
          "INSERT INTO space_settings VALUES ('last_opened_at', "
          "'2026-12-01T00:00:00.000Z')",
        )
        ..execute('PRAGMA user_version = 1'),
    );
    final db = SpaceDatabase(executor);
    addTearDown(db.close);

    await db
        .into(db.recentSearchEntries)
        .insert(
          RecentSearchEntriesCompanion.insert(searchText: 'x', folded: 'x'),
        );

    expect(await db.select(db.recentSearchEntries).get(), hasLength(1));
    expect(await db.lastOpenedAt(), DateTime.utc(2026, 12));
    expect(Variable.withInt(db.schemaVersion).value, 12);
  });

  test('should add the kept search results to a version 2 space', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(
          'CREATE TABLE space_settings (name TEXT NOT NULL PRIMARY KEY, '
          'value TEXT NOT NULL)',
        )
        ..execute(
          'CREATE TABLE recent_searches (position INTEGER NOT NULL PRIMARY '
          'KEY AUTOINCREMENT, search_text TEXT NOT NULL, folded TEXT NOT '
          'NULL UNIQUE)',
        )
        ..execute("INSERT INTO recent_searches VALUES (1, 'Daft', 'daft')")
        ..execute('PRAGMA user_version = 2'),
    );
    final db = SpaceDatabase(executor);
    addTearDown(db.close);

    await db
        .into(db.keptSearchResultEntries)
        .insert(
          KeptSearchResultEntriesCompanion.insert(
            folded: 'daft',
            filter: 'all',
            languageCode: 'fr',
            keptAt: DateTime.utc(2026, 12, 11),
            results: '{"results": []}',
          ),
        );

    expect(await db.select(db.keptSearchResultEntries).get(), hasLength(1));
    expect(await db.select(db.recentSearchEntries).get(), hasLength(1));
  });

  test('should add the kept catalog pages to a version 3 space', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(
          'CREATE TABLE space_settings (name TEXT NOT NULL PRIMARY KEY, '
          'value TEXT NOT NULL)',
        )
        ..execute('PRAGMA user_version = 3'),
    );
    final db = SpaceDatabase(executor);
    addTearDown(db.close);

    await db
        .into(db.keptCatalogPageEntries)
        .insert(
          KeptCatalogPageEntriesCompanion.insert(
            kind: 'album',
            pageId: 'MPREb_x',
            languageCode: 'fr',
            body: '{}',
            fetchedAt: DateTime.utc(2026, 12, 12),
            openedAt: DateTime.utc(2026, 12, 12),
          ),
        );

    expect(await db.select(db.keptCatalogPageEntries).get(), hasLength(1));
  });

  test('should add the library to a version 4 space', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(
          'CREATE TABLE space_settings (name TEXT NOT NULL PRIMARY KEY, '
          'value TEXT NOT NULL)',
        )
        ..execute('PRAGMA user_version = 4'),
    );
    final db = SpaceDatabase(executor);
    addTearDown(db.close);

    await db
        .into(db.libraryPlaylistEntries)
        .insert(
          LibraryPlaylistEntriesCompanion.insert(
            playlistId: 'PLGfGJFH5ltY8',
            position: 0,
            title: 'Pour courir',
            trackCount: 42,
            visibility: 'private',
          ),
        );
    await db
        .into(db.likedTrackEntries)
        .insert(
          LikedTrackEntriesCompanion.insert(
            videoId: '5NV6Rdv1a3I',
            position: 0,
            title: 'Get Lucky',
            artists: '[]',
          ),
        );

    expect(await db.select(db.libraryPlaylistEntries).get(), hasLength(1));
    expect(await db.select(db.likedTrackEntries).get(), hasLength(1));
  });

  test('should add the opened playlists to a version 5 space', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(
          'CREATE TABLE space_settings (name TEXT NOT NULL PRIMARY KEY, '
          'value TEXT NOT NULL)',
        )
        ..execute(_likedTracksV5)
        ..execute('PRAGMA user_version = 5'),
    );
    final db = SpaceDatabase(executor);
    addTearDown(db.close);

    await db
        .into(db.keptPlaylistEntries)
        .insert(
          KeptPlaylistEntriesCompanion.insert(
            playlistId: 'PLGfGJFH5ltY8',
            title: 'Pour courir',
            trackCount: 42,
            visibility: 'private',
            syncedAt: '2026-12-14T09:30:00.000Z',
          ),
        );
    await db
        .into(db.playlistTrackEntries)
        .insert(
          PlaylistTrackEntriesCompanion.insert(
            playlistId: 'PLGfGJFH5ltY8',
            position: 0,
            videoId: '5NV6Rdv1a3I',
            title: 'Get Lucky',
            artists: '[]',
          ),
        );

    expect(await db.select(db.keptPlaylistEntries).get(), hasLength(1));
    expect(await db.select(db.playlistTrackEntries).get(), hasLength(1));
  });

  test('should add the outbox to a version 6 space', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(
          'CREATE TABLE space_settings (name TEXT NOT NULL PRIMARY KEY, '
          'value TEXT NOT NULL)',
        )
        ..execute(_keptPlaylistsV6)
        ..execute(_playlistTracksV6)
        ..execute(_likedTracksV5)
        ..execute('PRAGMA user_version = 6'),
    );
    final db = SpaceDatabase(executor);
    addTearDown(db.close);

    await db
        .into(db.pendingChangeEntries)
        .insert(
          PendingChangeEntriesCompanion.insert(
            id: 'x',
            operation: 'track.rating',
            target: '5NV6Rdv1a3I',
            payload: '{}',
            createdAt: '2026-12-15T09:00:00.000Z',
            attempts: 0,
            failed: false,
          ),
        );

    expect(await db.select(db.pendingChangeEntries).get(), hasLength(1));
  });

  test('should add the playlist images to a version 7 space', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(
          'CREATE TABLE space_settings (name TEXT NOT NULL PRIMARY KEY, '
          'value TEXT NOT NULL)',
        )
        ..execute(_keptPlaylistsV6)
        ..execute(_playlistTracksV6)
        ..execute(_likedTracksV5)
        ..execute('PRAGMA user_version = 7'),
    );
    final db = SpaceDatabase(executor);
    addTearDown(db.close);

    await db
        .into(db.playlistImageEntries)
        .insert(
          PlaylistImageEntriesCompanion.insert(
            playlistId: 'PLGfGJFH5ltY8',
            image: Uint8List.fromList([1]),
          ),
        );

    expect(await db.select(db.playlistImageEntries).get(), hasLength(1));
  });

  test('should add the description to a version 8 space', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(_keptPlaylistsV6)
        ..execute(_playlistTracksV6)
        ..execute(
          "INSERT INTO kept_playlists VALUES ('PLGfGJFH5ltY8', 'Pour courir', "
          "42, 'private', NULL, '2026-12-14T09:30:00.000Z')",
        )
        ..execute(_likedTracksV5)
        ..execute('PRAGMA user_version = 8'),
    );
    final db = SpaceDatabase(executor);
    addTearDown(db.close);

    final row = await db.select(db.keptPlaylistEntries).getSingle();

    // Inconnue jusqu'à la prochaine synchronisation, pas vide.
    expect((row.title, row.description), ('Pour courir', null));
  });

  test('should add the row ids to a version 9 space', () async {
    final executor = NativeDatabase.memory(
      setup: (raw) => raw
        ..execute(_playlistTracksV6)
        ..execute(
          "INSERT INTO playlist_tracks VALUES ('PLGfGJFH5ltY8', 0, "
          "'5NV6Rdv1a3I', 'Get Lucky', '[]', NULL, NULL)",
        )
        ..execute(_likedTracksV5)
        ..execute('PRAGMA user_version = 9'),
    );
    final db = SpaceDatabase(executor);
    addTearDown(db.close);

    final row = await db.select(db.playlistTrackEntries).getSingle();

    expect((row.title, row.itemId), ('Get Lucky', null));
  });
}
