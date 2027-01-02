import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/domain/download_store.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';

/// Téléchargements dans la base chiffrée de l'espace du compte (ADR 0006) :
/// gardés à la déconnexion, effacés avec l'espace, invisibles des autres
/// comptes.
final class DriftDownloadStore implements DownloadStore {
  const new(this._db);

  final SpaceDatabase _db;

  $DownloadEntriesTable get _table => _db.downloadEntries;

  // `rowid` garde l'ordre des titres demandés ensemble.
  SimpleSelectStatement<$DownloadEntriesTable, DownloadRow> get _rows =>
      _db.select(_table)..orderBy([
        (row) => OrderingTerm.desc(row.requestedAt),
        (row) => OrderingTerm.asc(row.rowId),
      ]);

  @override
  Stream<List<Download>> watch() => _rows.watch().map(_readAll);

  @override
  Future<List<Download>> all() async => _readAll(await _rows.get());

  @override
  Future<void> save(List<Download> downloads) => _db.batch(
    (batch) => batch.insertAllOnConflictUpdate(_table, [
      for (final download in downloads) _rowOf(download),
    ]),
  );

  @override
  Future<void> mark(DownloadId id, DownloadStatus status) =>
      (_db.update(_table)..where((row) => row.videoId.equals(id.value))).write(
        DownloadEntriesCompanion(status: Value(status.name)),
      );

  @override
  Future<void> markPlayed(DownloadId id, DateTime at) =>
      (_db.update(_table)..where((row) => row.videoId.equals(id.value))).write(
        DownloadEntriesCompanion(playedAt: Value(at.toUtc().toIso8601String())),
      );

  @override
  Future<void> remove(Set<DownloadId> ids) => _db.transaction(() async {
    for (final id in ids) {
      await (_db.delete(
        _table,
      )..where((row) => row.videoId.equals(id.value))).go();
      // Ses paroles partent avec lui (US-LYRICS-03).
      await (_db.delete(
        _db.downloadLyricsEntries,
      )..where((row) => row.videoId.equals(id.value))).go();
    }
    await _forgetUnusedImages();
  });

  Future<void> _forgetUnusedImages() async {
    final shown = {
      for (final download in await all())
        for (final uri in download.track.images) '$uri',
    };
    final artworks = _db.downloadArtworkEntries;
    final kept = await (_db.selectOnly(
      artworks,
    )..addColumns([artworks.uri])).map((row) => row.read(artworks.uri)).get();
    for (final uri in kept.nonNulls.where((uri) => !shown.contains(uri))) {
      await (_db.delete(artworks)..where((row) => row.uri.equals(uri))).go();
    }
  }

  static DownloadEntriesCompanion _rowOf(Download download) {
    final track = download.track;
    return DownloadEntriesCompanion.insert(
      videoId: track.id.value,
      title: track.title,
      artists: creditsJson(track.artists),
      album: Value(albumJson(track.album)),
      durationSeconds: Value(track.duration?.inSeconds),
      artwork: Value(track.artwork?.uri.toString()),
      status: download.status.name,
      requestedAt: download.requestedAt.toUtc().toIso8601String(),
    );
  }

  static List<Download> _readAll(List<DownloadRow> rows) => [
    ...rows.map(_read).nonNulls,
  ];

  /// Ligne relue : un identifiant, un état ou une date invalide l'écarte.
  static Download? _read(DownloadRow row) {
    final id = DownloadId.create(row.videoId).fold((id) => id, (_) => null);
    final status = DownloadStatus.values.asNameMap()[row.status];
    final requestedAt = DateTime.tryParse(row.requestedAt);
    if (id == null || status == null || requestedAt == null) return null;
    return Download(
      track: DownloadTrack(
        id: id,
        title: row.title,
        artists: artistsOf(row.artists),
        album: albumOf(row.album),
        duration: durationOf(row.durationSeconds),
        artwork: ArtworkUrl.parse(row.artwork),
      ),
      status: status,
      requestedAt: requestedAt,
      playedAt: DateTime.tryParse(row.playedAt ?? ''),
    );
  }
}
