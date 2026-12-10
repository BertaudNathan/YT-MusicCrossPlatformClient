import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_recent_searches.dart';

import 'recent_searches_contract.dart';

void main() {
  group('MemoryRecentSearches', () {
    recentSearchesContract(() async => MemoryRecentSearches());
  });
}
