import 'package:drift/drift.dart';

/// Dernières pages album, artiste et playlist ouvertes (US-LIBRARY-05), au
/// format du contrat d'API, relues et validées comme une réponse du serveur.
@DataClassName('KeptCatalogPageRow')
class KeptCatalogPageEntries extends Table {
  @override
  String get tableName => 'kept_catalog_pages';

  /// `album`, `artist` ou `playlist`.
  TextColumn get kind => text()();

  TextColumn get pageId => text()();

  TextColumn get languageCode => text()();

  /// Corps de la page, en JSON.
  TextColumn get body => text()();

  DateTimeColumn get fetchedAt => dateTime()();

  DateTimeColumn get openedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {kind, pageId, languageCode};
}
