import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';

void main() {
  test('should start with all kinds of results', () {
    expect(SearchFilter.values.first, SearchFilter.all);
  });

  test('should name every filter as the server contract does', () {
    expect(SearchFilter.values.map((f) => f.apiValue), [
      'all',
      'songs',
      'videos',
      'albums',
      'artists',
      'playlists',
    ]);
  });
}
