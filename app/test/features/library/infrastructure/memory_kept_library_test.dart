import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_library.dart';

import 'kept_library_contract.dart';

void main() {
  group('MemoryKeptLibrary', () {
    keptLibraryContract(() async => MemoryKeptLibrary());
  });
}
