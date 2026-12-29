import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';

import '../stats_fakes.dart';

const _page = 'UCRr1xG_2WIDs18a6cIiCxeA';
final ArtworkUrl _cover = ArtworkUrl.parse('https://i.ytimg.com/cover.jpg')!;
final ArtworkUrl _photo = ArtworkUrl.parse('https://i.ytimg.com/photo.jpg')!;

void main() {
  final track = listeningOf(1, startedAt: DateTime.utc(2026)).track;
  RankedArtist artistOf(String? pageId) => RankedArtist(
    artist: Credit('Daft Punk', pageId: pageId),
    listened: const Duration(minutes: 3),
    mostHeard: track,
  );

  group('StatsArtworks', () {
    test('should give the images known on the device', () {
      final artworks = StatsArtworks(
        tracks: {track.id: _cover},
        artists: {_page: _photo},
      );

      expect(artworks.ofTrack(track), _cover);
      expect(artworks.ofArtist(artistOf(_page)), _photo);
    });

    test('should fall back on the video thumbnail of a track', () {
      expect(
        const StatsArtworks().ofTrack(track)?.uri,
        Uri.parse('https://i.ytimg.com/vi/5NV6Rdv1a3I/mqdefault.jpg'),
      );
    });

    test('should show an artist without photo by their most heard track', () {
      final artworks = StatsArtworks(tracks: {track.id: _cover});

      expect(artworks.ofArtist(artistOf(_page)), _cover);
      expect(artworks.ofArtist(artistOf(null)), _cover);
    });
  });
}
