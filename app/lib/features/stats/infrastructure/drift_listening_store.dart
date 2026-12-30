import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_ids.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';
import 'package:ytmusic_client/features/stats/domain/listening_store.dart';

/// Historique dans la base chiffrée de l'espace du compte (ADR 0006) : gardé
/// à la déconnexion, effacé avec l'espace, invisible des autres comptes.
final class DriftListeningStore implements ListeningStore {
  const new(this._db);

  final SpaceDatabase _db;

  $ListeningEventEntriesTable get _table => _db.listeningEventEntries;

  @override
  Future<void> save(ListeningEvent event) =>
      _db.into(_table).insertOnConflictUpdate(_rowOf(event));

  @override
  Future<List<ListeningEvent>> ofYear(int year) async =>
      _readAll(await _yearQuery(year).get());

  @override
  Stream<List<ListeningEvent>> watchYear(int year) =>
      _yearQuery(year).watch().map(_readAll);

  @override
  Future<List<int>> years() async => _readYears(await _yearsQuery().get());

  @override
  Stream<List<int>> watchYears() => _yearsQuery().watch().map(_readYears);

  // L'heure locale commence par son année : « 2026-01-01T… ».
  Expression<String> get _yearOf => _table.startedAtLocal.substr(1, 4);

  JoinedSelectStatement<HasResultSet, dynamic> _yearsQuery() =>
      _db.selectOnly(_table, distinct: true)
        ..addColumns([_yearOf])
        ..orderBy([OrderingTerm.desc(_yearOf)]);

  List<int> _readYears(List<TypedResult> rows) => [
    ...rows.map((row) => int.tryParse(row.read(_yearOf) ?? '')).nonNulls,
  ];

  // Les heures locales ISO 8601 se classent comme du texte : « 2026 » vient
  // juste avant « 2026-01-01T00:00:00.000 ».
  SimpleSelectStatement<$ListeningEventEntriesTable, ListeningEventRow>
  _yearQuery(int year) => _db.select(_table)
    ..where((row) => _isIn(row, year))
    ..orderBy([(row) => OrderingTerm.asc(row.startedAtLocal)]);

  static Expression<bool> _isIn($ListeningEventEntriesTable row, int year) =>
      row.startedAtLocal.isBiggerOrEqualValue('$year') &
      row.startedAtLocal.isSmallerThanValue('${year + 1}');

  static List<ListeningEvent> _readAll(List<ListeningEventRow> rows) => [
    ...rows.map(_read).nonNulls,
  ];

  @override
  Future<void> erase(ListeningScope scope) {
    final erasing = _db.delete(_table);
    switch (scope) {
      case OneListen(:final id):
        erasing.where((row) => row.eventId.equals(id.value));
      case ListensOfYear(:final year):
        erasing.where((row) => _isIn(row, year));
      case EveryListen():
        break;
    }
    return erasing.go();
  }

  @override
  Future<void> removeBefore(int year) => (_db.delete(
    _table,
  )..where((row) => row.startedAtLocal.isSmallerThanValue('$year'))).go();

  static ListeningEventEntriesCompanion _rowOf(ListeningEvent event) {
    final local = event.startedAt.toUtc().add(event.utcOffset);
    return ListeningEventEntriesCompanion.insert(
      eventId: event.id.value,
      videoId: event.track.id.value,
      title: event.track.title,
      artists: creditsJson([
        for (final artist in event.track.artists)
          Credit(artist.name, pageId: artist.pageId),
      ]),
      startedAtLocal: local.toIso8601String().replaceFirst('Z', ''),
      utcOffsetMinutes: event.utcOffset.inMinutes,
      listenedMs: event.listened.inMilliseconds,
      qualified: event.qualified,
    );
  }

  /// Ligne relue : un identifiant ou une date invalide l'écarte.
  static ListeningEvent? _read(ListeningEventRow row) {
    final id = ListeningEventId.create(row.eventId)
        .fold((id) => id, (_) => null);
    final trackId = ListenedTrackId.create(row.videoId)
        .fold((id) => id, (_) => null);
    final local = DateTime.tryParse('${row.startedAtLocal}Z');
    if (id == null || trackId == null || local == null) return null;
    final utcOffset = Duration(minutes: row.utcOffsetMinutes);
    return ListeningEvent(
      id: id,
      track: ListenedTrack(
        id: trackId,
        title: row.title,
        artists: artistsOf(row.artists),
      ),
      startedAt: local.subtract(utcOffset),
      utcOffset: utcOffset,
      listened: Duration(milliseconds: row.listenedMs),
      qualified: row.qualified,
    );
  }
}
