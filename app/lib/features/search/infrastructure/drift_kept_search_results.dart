import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/search/domain/kept_search_results.dart';
import 'package:ytmusic_client/features/search/infrastructure/search_result_mapper.dart';

/// Résultats gardés dans la base chiffrée de l'espace du compte (ADR 0006) :
/// retrouvés après une relance de l'app, effacés avec l'espace, invisibles
/// des autres comptes.
final class DriftKeptSearchResults implements KeptSearchResults {
  const new(this._db);

  final SpaceDatabase _db;

  $KeptSearchResultEntriesTable get _table => _db.keptSearchResultEntries;

  @override
  Future<KeptResults?> find(SearchKey key) async {
    final row = await (_db.select(
      _table,
    )..where((row) => _matches(row, key))).getSingleOrNull();
    if (row == null) return null;
    // Relu comme une réponse du serveur : un contenu invalide est ignoré.
    final results = searchResultsFrom(_decode(row.results));
    if (results == null) return null;
    return (results: results, keptAt: row.keptAt.toUtc());
  }

  @override
  Future<void> keep(SearchKey key, KeptResults kept) => _db
      .into(_table)
      .insertOnConflictUpdate(
        KeptSearchResultEntriesCompanion.insert(
          folded: key.text,
          filter: key.filter.apiValue,
          languageCode: key.languageCode,
          keptAt: kept.keptAt,
          results: jsonEncode({
            'results': kept.results.map(searchResultToJson).toList(),
          }),
        ),
      );

  @override
  Future<void> forget(String foldedText) =>
      (_db.delete(_table)..where((row) => row.folded.equals(foldedText))).go();

  @override
  Future<void> dropKeptUntil(DateTime limit) => (_db.delete(
    _table,
  )..where((row) => row.keptAt.isSmallerOrEqualValue(limit))).go();

  @override
  Future<void> clear() => _db.delete(_table).go();

  static Expression<bool> _matches(
    $KeptSearchResultEntriesTable row,
    SearchKey key,
  ) =>
      row.folded.equals(key.text) &
      row.filter.equals(key.filter.apiValue) &
      row.languageCode.equals(key.languageCode);

  static Object? _decode(String raw) {
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }
}
