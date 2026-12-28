import 'package:drift/drift.dart';

/// Résultats des recherches récentes (US-SEARCH-01), gardés 30 minutes pour
/// les rouvrir sans réseau, app relancée comprise. Au format du contrat
/// d'API, relus et validés comme une réponse du serveur.
@DataClassName('KeptSearchResultRow')
class KeptSearchResultEntries extends Table {
  @override
  String get tableName => 'kept_search_results';

  /// Texte recherché en minuscules.
  TextColumn get folded => text()();

  TextColumn get filter => text()();

  TextColumn get languageCode => text()();

  DateTimeColumn get keptAt => dateTime()();

  /// Corps `SearchResults` du contrat, en JSON.
  TextColumn get results => text()();

  @override
  Set<Column<Object>> get primaryKey => {folded, filter, languageCode};
}
