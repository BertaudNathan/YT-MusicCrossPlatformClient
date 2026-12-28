import 'package:drift/drift.dart';

/// Historique d'écoute du compte (US-STATS-02), lu par `features/stats/`
/// seulement (rgpd.md). Ni appareil, ni lieu, ni compte.
@DataClassName('ListeningEventRow')
class ListeningEventEntries extends Table {
  @override
  String get tableName => 'listening_events';

  /// UUID version 4, aléatoire.
  TextColumn get eventId => text()();

  TextColumn get videoId => text()();

  TextColumn get title => text()();

  /// Artistes crédités, en JSON : `[{"name": …, "pageId": …}]`.
  TextColumn get artists => text()();

  /// Heure locale du début, ISO 8601 sans décalage : elle donne l'année
  /// civile de l'écoute, quel que soit le fuseau d'aujourd'hui.
  TextColumn get startedAtLocal => text()();

  /// Décalage de cette heure locale avec UTC.
  IntColumn get utcOffsetMinutes => integer()();

  /// Temps réellement entendu, en millisecondes.
  IntColumn get listenedMs => integer()();

  /// Écoute qui compte (`QualifiedPlay`).
  BoolColumn get qualified => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {eventId};
}
