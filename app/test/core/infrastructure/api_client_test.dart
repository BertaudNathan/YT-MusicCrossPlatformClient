import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/api_client.dart';

void main() {
  test('should target the local server by default', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final dio = container.read(apiClientProvider);

    expect(dio.options.baseUrl, 'http://127.0.0.1:8000');
    expect(dio.options.contentType, 'application/json');
  });
}
