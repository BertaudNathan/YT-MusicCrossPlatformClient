import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/search_result_mapper.dart';

import '../application/search_fakes.dart';

void main() {
  test('should write results in the API format and read them back', () {
    final withArtwork = [
      ...sampleResults,
      ArtistResult(
        id: idOf(CatalogKind.artist, 'UCRr1xG_2WIDs18a6cIiCxeA'),
        title: 'Daft Punk',
        artwork: ArtworkUrl.parse('https://lh3.googleusercontent.com/a=w120'),
      ),
    ];
    final json = withArtwork.map(searchResultToJson).toList();

    final read = searchResultsFrom({'results': json});

    expect(read?.map(searchResultToJson), json);
    expect(
      (read?.last as ArtistResult?)?.artwork?.uri.host,
      'lh3.googleusercontent.com',
    );
  });

  test('should write a track as the server does', () {
    expect(searchResultToJson(sampleResults[1]), {
      'kind': 'track',
      'videoId': 'khnokW3Mw24',
      'title': 'Instant Crush',
      'type': 'song',
      'artists': [
        {'name': 'Daft Punk', 'artistId': 'UCRr1xG_2WIDs18a6cIiCxeA'},
        {'name': 'Julian Casablancas'},
      ],
      'albumTitle': 'Random Access Memories',
      'albumId': 'MPREb_K8qWMWVqXGi',
      'durationSeconds': 338,
      'explicit': false,
    });
  });
}
