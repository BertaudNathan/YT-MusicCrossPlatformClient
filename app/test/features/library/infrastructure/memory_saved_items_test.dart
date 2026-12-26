import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_saved_items.dart';

import 'saved_items_contract.dart';

void main() {
  group('MemorySavedItems', () {
    savedItemsContract(() async => MemorySavedItems());
  });
}
