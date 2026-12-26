import 'package:drift/drift.dart';

/// Albums et artistes enregistrés dans la bibliothèque (US-LIBRARY-03),
/// relus et validés comme une réponse du serveur.
@DataClassName('SavedItemRow')
class SavedItemEntries extends Table {
  @override
  String get tableName => 'saved_items';

  /// `album` ou `artist`.
  TextColumn get kind => text()();

  TextColumn get itemId => text()();

  TextColumn get title => text()();

  TextColumn get subtitle => text().nullable()();

  TextColumn get artwork => text().nullable()();

  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {kind, itemId};
}
