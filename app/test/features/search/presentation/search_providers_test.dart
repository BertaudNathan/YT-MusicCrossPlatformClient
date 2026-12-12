import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/search/infrastructure/drift_kept_search_results.dart';
import 'package:ytmusic_client/features/search/infrastructure/drift_recent_searches.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_kept_search_results.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_recent_searches.dart';
import 'package:ytmusic_client/features/search/presentation/search_providers.dart';

import '../../auth/presentation/space_switch_harness.dart';

/// Type du stockage donné par [provider], avant puis pendant un changement
/// de compte.
Future<(Object, Object)> _beforeAndWhileSwitching(
  ProviderListenable<Object> provider, {
  bool withSpaces = true,
}) async {
  final switching = SpaceSwitch(withSpaces: withSpaces);
  final container = ProviderContainer(overrides: switching.overrides);
  addTearDown(container.dispose);
  container.listen(provider, (_, _) {});
  await pumpEventQueue();
  final before = container.read(provider);
  switching.switchAccount(container);
  await pumpEventQueue();
  return (before, container.read(provider));
}

void main() {
  group('recentSearchesProvider', () {
    test('should not use the last space while the next one opens', () async {
      final (before, during) = await _beforeAndWhileSwitching(
        recentSearchesProvider,
      );

      expect(before, isA<DriftRecentSearches>());
      expect(during, isA<MemoryRecentSearches>());
    });

    test('should never keep the searches of the last account', () async {
      final (before, after) = await _beforeAndWhileSwitching(
        recentSearchesProvider,
        withSpaces: false,
      );

      expect(after, isNot(same(before)));
    });
  });

  group('keptSearchResultsProvider', () {
    test('should not use the last space while the next one opens', () async {
      final (before, during) = await _beforeAndWhileSwitching(
        keptSearchResultsProvider,
      );

      expect(before, isA<DriftKeptSearchResults>());
      expect(during, isA<MemoryKeptSearchResults>());
    });
  });
}
