import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_ids.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';

/// Images des classements d'une année. L'historique n'en garde aucune
/// (stats.md) : elles viennent de ce que l'appareil connaît déjà.
@immutable
final class StatsArtworks {
  const new({this.tracks = const {}, this.artists = const {}});

  /// Pochettes connues, par titre.
  final Map<ListenedTrackId, ArtworkUrl> tracks;

  /// Photos connues, par page d'artiste.
  final Map<String, ArtworkUrl> artists;

  /// Pochette connue, sinon la miniature de la vidéo : sans les bandes
  /// noires des plus grandes.
  ArtworkUrl? ofTrack(ListenedTrack track) =>
      tracks[track.id] ??
      ArtworkUrl.parse(
        'https://i.ytimg.com/vi/${track.id.value}/mqdefault.jpg',
      );

  /// Photo connue, sinon la pochette du titre le plus écouté de l'artiste.
  /// Rien n'est demandé au serveur : il apprendrait le classement.
  ArtworkUrl? ofArtist(RankedArtist ranked) =>
      artists[ranked.artist.pageId] ?? ofTrack(ranked.mostHeard);
}

/// Cherche sur l'appareil les images des classements ; implémenté dans
/// l'infrastructure.
abstract interface class StatsArtworkFinder {
  Future<StatsArtworks> of(YearlyStats stats);
}
