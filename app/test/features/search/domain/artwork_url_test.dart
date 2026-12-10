import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/search/domain/artwork_url.dart';

void main() {
  for (final url in [
    'https://yt3.googleusercontent.com/a=w544',
    'https://i.ytimg.com/vi/x/hq.jpg',
    'https://yt3.ggpht.com/b',
    'https://googleusercontent.com/c',
  ]) {
    test('should accept a picture served by Google: $url', () {
      expect(ArtworkUrl.parse(url)?.uri, Uri.parse(url));
    });
  }

  for (final url in [
    'http://yt3.googleusercontent.com/a',
    'https://evil.com/googleusercontent.com/a',
    'https://googleusercontent.com.evil.com/a',
    'https://evilgoogleusercontent.com/a',
    'https://user@yt3.googleusercontent.com/a',
    'https://yt3.googleusercontent.com:8443/a',
    'javascript:alert(1)',
    'not a url',
    'https://yt3.googleusercontent.com/${'a' * 2048}',
  ]) {
    test('should drop any other picture: $url', () {
      expect(ArtworkUrl.parse(url), isNull);
    });
  }

  test('should drop a missing picture', () {
    expect(ArtworkUrl.parse(null), isNull);
  });

  test('should compare pictures by address', () {
    const url = 'https://i.ytimg.com/vi/x/hq.jpg';

    expect(ArtworkUrl.parse(url), ArtworkUrl.parse(url));
    expect(ArtworkUrl.parse(url).hashCode, ArtworkUrl.parse(url).hashCode);
  });
}
