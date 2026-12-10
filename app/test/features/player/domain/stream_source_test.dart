import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';

void main() {
  final source = StreamSource(
    uri: Uri.parse('https://api.test/v1/streams/khnokW3Mw24'),
    headers: const {'Authorization': 'Bearer ya29.secret'},
  );

  test('should keep the address and headers to open the stream', () {
    expect(source.uri.path, '/v1/streams/khnokW3Mw24');
    expect(source.headers, {'Authorization': 'Bearer ya29.secret'});
  });

  test('should never show the token when printed', () {
    expect(source.toString(), isNot(contains('ya29')));
    expect(source.toString(), isNot(contains('khnokW3Mw24')));
  });
}
