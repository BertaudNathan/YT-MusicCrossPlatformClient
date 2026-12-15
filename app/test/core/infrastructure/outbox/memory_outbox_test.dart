import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';

import 'outbox_contract.dart';

void main() {
  group('MemoryOutbox', () {
    outboxContract(() async => MemoryOutbox());
  });
}
