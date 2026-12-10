import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/search/domain/recent_searches.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';

/// Recherches récentes dans la base chiffrée de l'espace du compte
/// (ADR 0006) : effacées avec l'espace, invisibles des autres comptes.
final class DriftRecentSearches implements RecentSearches {
  const new(this._db);

  final SpaceDatabase _db;

  @override
  Stream<List<SearchQuery>> watch() {
    final latest = _db.select(_db.recentSearchEntries)
      ..orderBy([(row) => OrderingTerm.desc(row.position)])
      ..limit(RecentSearches.capacity);
    // Relu de la base comme toute entrée externe : une ligne invalide est
    // ignorée.
    return latest.watch().map(
      (rows) => [
        for (final row in rows)
          ?SearchQuery.create(row.searchText).fold((q) => q, (_) => null),
      ],
    );
  }

  @override
  Future<void> remember(SearchQuery query) => _db.transaction(() async {
    await _delete(query);
    await _db
        .into(_db.recentSearchEntries)
        .insert(
          RecentSearchEntriesCompanion.insert(
            searchText: query.text,
            folded: _fold(query),
          ),
        );
    await _keepLatest();
  });

  @override
  Future<void> forget(SearchQuery query) => _delete(query);

  @override
  Future<void> clear() => _db.delete(_db.recentSearchEntries).go();

  Future<void> _delete(SearchQuery query) => (_db.delete(
    _db.recentSearchEntries,
  )..where((row) => row.folded.equals(_fold(query)))).go();

  Future<void> _keepLatest() async {
    final kept = _db.selectOnly(_db.recentSearchEntries)
      ..addColumns([_db.recentSearchEntries.position])
      ..orderBy([OrderingTerm.desc(_db.recentSearchEntries.position)])
      ..limit(RecentSearches.capacity);
    await (_db.delete(
      _db.recentSearchEntries,
    )..where((row) => row.position.isNotInQuery(kept))).go();
  }

  static String _fold(SearchQuery query) => query.text.toLowerCase();
}
