import 'package:drift/drift.dart';

/// Recherches récentes du compte (US-SEARCH-01) : le texte seul, sans date,
/// par minimisation (rgpd.md). L'ordre d'insertion donne la plus récente.
@DataClassName('RecentSearchRow')
class RecentSearchEntries extends Table {
  @override
  String get tableName => 'recent_searches';

  IntColumn get position => integer().autoIncrement()();

  TextColumn get searchText => text()();

  /// Texte en minuscules : une seule entrée par recherche, à la casse près.
  TextColumn get folded => text().unique()();
}
