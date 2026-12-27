import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';

/// Complète les crédits des titres téléchargés avec ceux de la bibliothèque.
///
/// Le serveur trouve les pages des artistes et de l'album en plusieurs
/// synchronisations (ADR 0027) : un titre téléchargé avant n'a que le nom de
/// sa chaîne. Tout se lit dans la base du compte, sans requête.
final class DriftDownloadCredits {
  const new(this._db);

  final SpaceDatabase _db;

  $DownloadEntriesTable get _downloads => _db.downloadEntries;
  $LikedTrackEntriesTable get _liked => _db.likedTrackEntries;
  $PlaylistTrackEntriesTable get _playlists => _db.playlistTrackEntries;

  /// À chaque changement des titres aimés ou des playlists gardées.
  Stream<void> get sourceChanges =>
      _db.tableUpdates(TableUpdateQuery.onAllTables([_liked, _playlists]));

  /// Reprend les crédits plus complets que ceux gardés ; rend vrai si un
  /// téléchargement a changé.
  Future<bool> complete() => _db.transaction(() async {
    final better = <String, _Credits>{};
    for (final (row, known) in await _pairs()) {
      final current = better[row.videoId] ?? _readRow(row);
      final completed = _completed(current, known);
      if (completed != null) better[row.videoId] = completed;
    }
    for (final MapEntry(key: id, value: credits) in better.entries) {
      await (_db.update(
        _downloads,
      )..where((row) => row.videoId.equals(id))).write(
        DownloadEntriesCompanion(
          artists: Value(creditsJson(credits.artists)),
          album: Value(albumJson(credits.album)),
        ),
      );
    }
    return better.isNotEmpty;
  });

  /// Chaque téléchargement avec les crédits de ses copies dans la
  /// bibliothèque.
  Future<List<(DownloadRow, _Credits)>> _pairs() async {
    final liked = _db.select(_downloads).join([
      innerJoin(_liked, _liked.videoId.equalsExp(_downloads.videoId)),
    ]);
    final listed = _db.select(_downloads).join([
      innerJoin(_playlists, _playlists.videoId.equalsExp(_downloads.videoId)),
    ]);
    return [
      for (final row in await liked.get())
        (
          row.readTable(_downloads),
          _creditsOf(
            row.readTable(_liked).artists,
            row.readTable(_liked).album,
          ),
        ),
      for (final row in await listed.get())
        (
          row.readTable(_downloads),
          _creditsOf(
            row.readTable(_playlists).artists,
            row.readTable(_playlists).album,
          ),
        ),
    ];
  }
}

typedef _Credits = ({List<Credit> artists, Credit? album});

_Credits _readRow(DownloadRow row) => _creditsOf(row.artists, row.album);

_Credits _creditsOf(String artists, String? album) =>
    (artists: artistsOf(artists), album: albumOf(album));

/// [current] complété par [known], ou `null` s'il n'y gagne rien.
_Credits? _completed(_Credits current, _Credits known) {
  final artists = _richness(known.artists) > _richness(current.artists);
  final album = current.album?.pageId == null && known.album?.pageId != null;
  if (!artists && !album) return null;
  return (
    artists: artists ? known.artists : current.artists,
    album: album ? known.album : current.album,
  );
}

/// Pages d'abord, puis photos.
int _richness(List<Credit> artists) {
  var score = 0;
  for (final artist in artists) {
    if (artist.pageId == null) continue;
    score += artist.artwork == null ? _page : _page + 1;
  }
  return score;
}

const _page = 1000;
