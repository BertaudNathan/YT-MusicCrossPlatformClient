import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';
import 'package:ytmusic_client/features/stats/domain/listening_ids.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';

/// Table de titres gardés, et ses colonnes utiles.
typedef _Tracks = ({
  TableInfo<Table, Object?> table,
  Expression<String> videoId,
  Expression<String> artists,
  Expression<String> artwork,
});

/// Images trouvées dans l'espace du compte : titres aimés, playlists
/// ouvertes, téléchargements et artistes enregistrés (ADR 0036). Lues
/// seulement, et revalidées.
final class DriftStatsArtworks implements StatsArtworkFinder {
  const new(this._db);

  /// Titres d'un artiste regardés dans chaque table, au plus.
  static const _tracksPerArtist = 20;

  final SpaceDatabase _db;

  @override
  Future<StatsArtworks> of(YearlyStats stats) async {
    final tracks = {
      for (final ranked in stats.topTracks) ranked.track.id,
      for (final ranked in stats.topArtists) ranked.mostHeard.id,
    };
    final pages = [
      for (final ranked in stats.topArtists) ?ranked.artist.pageId,
    ];
    return StatsArtworks(
      tracks: await _covers(tracks),
      artists: {for (final page in pages) page: ?await _photoOf(page)},
    );
  }

  List<_Tracks> get _sources {
    final liked = _db.likedTrackEntries;
    final listed = _db.playlistTrackEntries;
    final downloaded = _db.downloadEntries;
    return [
      (
        table: liked,
        videoId: liked.videoId,
        artists: liked.artists,
        artwork: liked.artwork,
      ),
      (
        table: listed,
        videoId: listed.videoId,
        artists: listed.artists,
        artwork: listed.artwork,
      ),
      (
        table: downloaded,
        videoId: downloaded.videoId,
        artists: downloaded.artists,
        artwork: downloaded.artwork,
      ),
    ];
  }

  Future<Map<ListenedTrackId, ArtworkUrl>> _covers(
    Set<ListenedTrackId> tracks,
  ) async {
    final found = <String, ArtworkUrl>{};
    for (final source in _sources) {
      final rows =
          await (_db.selectOnly(source.table)
                ..addColumns([source.videoId, source.artwork])
                ..where(source.videoId.isIn(tracks.map((id) => id.value))))
              .get();
      for (final row in rows) {
        final cover = ArtworkUrl.parse(row.read(source.artwork));
        if (cover != null) {
          found.putIfAbsent(row.read(source.videoId)!, () => cover);
        }
      }
    }
    return {for (final id in tracks) id: ?found[id.value]};
  }

  Future<ArtworkUrl?> _photoOf(String page) async {
    final saved = _db.savedItemEntries;
    final artist =
        await (_db.select(saved)..where(
              (row) => row.kind.equals('artist') & row.itemId.equals(page),
            ))
            .getSingleOrNull();
    final photo = ArtworkUrl.parse(artist?.artwork);
    if (photo != null) return photo;
    for (final source in _sources) {
      final credited = await _creditedPhoto(source, page);
      if (credited != null) return credited;
    }
    return null;
  }

  /// Photo gardée avec un titre qui crédite l'artiste (ADR 0027).
  Future<ArtworkUrl?> _creditedPhoto(_Tracks source, String page) async {
    final rows =
        await (_db.selectOnly(source.table)
              ..addColumns([source.artists])
              ..where(
                source.artists.contains(page) &
                    source.artists.contains('"artwork"'),
              )
              ..limit(_tracksPerArtist))
            .get();
    // La recherche est large : seule la page exacte compte.
    return rows
        .expand((row) => artistsOf(row.read(source.artists)!))
        .where((credit) => credit.pageId == page)
        .map((credit) => credit.artwork)
        .nonNulls
        .firstOrNull;
  }
}
