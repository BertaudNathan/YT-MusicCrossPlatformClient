import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_store.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';
import 'package:ytmusic_client/features/lyrics/infrastructure/lyrics_json.dart';

/// Paroles des titres téléchargés dans la base chiffrée de l'espace
/// (ADR 0006) ; `DriftDownloadStore` les oublie avec leur titre.
final class DriftLyricsStore implements LyricsStore {
  const new(this._db);

  final SpaceDatabase _db;

  $DownloadLyricsEntriesTable get _table => _db.downloadLyricsEntries;

  @override
  Future<Result<Lyrics, LyricsFailure>?> of(
    LyricsTrackId track,
    DateTime now,
  ) async {
    final row =
        await (_db.select(_table)..where(
              (row) => row.videoId.equals(track.value) & _settled(row, now),
            ))
            .getSingleOrNull();
    if (row == null) return null;
    final raw = row.lyrics;
    if (raw == null) return const Err(LyricsFailure.none);
    final lyrics = _read(raw);
    return lyrics == null ? null : Success(lyrics);
  }

  @override
  Future<Set<LyricsTrackId>> settled(DateTime now) async {
    final rows =
        await (_db.selectOnly(_table)
              ..addColumns([_table.videoId])
              ..where(_settled(_table, now)))
            .map((row) => row.read(_table.videoId))
            .get();
    return {
      for (final raw in rows.nonNulls)
        ?LyricsTrackId.create(raw).fold((id) => id, (_) => null),
    };
  }

  @override
  Future<void> keep(LyricsTrackId track, Lyrics? lyrics, DateTime at) =>
      _db.transaction(() async {
        final downloads = _db.downloadEntries;
        final download = await (_db.select(
          downloads,
        )..where((row) => row.videoId.equals(track.value))).getSingleOrNull();
        // Retiré pendant la demande : ses paroles ne doivent pas rester.
        if (download == null) return;
        await _db
            .into(_table)
            .insertOnConflictUpdate(
              DownloadLyricsEntriesCompanion.insert(
                videoId: track.value,
                lyrics: Value(
                  lyrics == null ? null : jsonEncode(jsonOf(lyrics)),
                ),
                askedAt: at.toUtc().toIso8601String(),
              ),
            );
      });

  /// Paroles gardées, ou absence encore récente.
  static Expression<bool> _settled(
    $DownloadLyricsEntriesTable row,
    DateTime now,
  ) {
    final limit = now.toUtc().subtract(LyricsStore.absence);
    return row.lyrics.isNotNull() |
        row.askedAt.isBiggerThanValue(limit.toIso8601String());
  }

  static Lyrics? _read(String raw) {
    try {
      return lyricsFrom(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }
}
