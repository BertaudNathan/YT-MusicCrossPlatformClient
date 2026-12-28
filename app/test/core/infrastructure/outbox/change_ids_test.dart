import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/change_ids.dart';

const _hex = '[0-9a-f]';

void main() {
  test('should make a random version 4 UUID, as the server asks', () {
    final keys = {for (var i = 0; i < 50; i++) newCreationKey()};

    expect(keys, hasLength(50));
    for (final key in keys) {
      expect(
        key,
        matches(
          RegExp('^$_hex{8}-$_hex{4}-4$_hex{3}-[89ab]$_hex{3}-$_hex{12}\$'),
        ),
      );
    }
  });
}
