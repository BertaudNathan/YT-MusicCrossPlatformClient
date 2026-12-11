import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_kept_search_results.dart';

import 'kept_search_results_contract.dart';

void main() {
  group('MemoryKeptSearchResults', () {
    keptSearchResultsContract(() async => MemoryKeptSearchResults());
  });
}
