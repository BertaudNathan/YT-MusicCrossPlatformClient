import 'package:ytmusic_client/features/search/domain/kept_catalog_pages.dart';

/// Pages gardées en mémoire, le temps de la session : web, sans espace
/// local.
final class MemoryKeptCatalogPages implements KeptCatalogPages {
  final _pages = <KeptPageKey, ({KeptPage page, DateTime openedAt})>{};

  @override
  Future<KeptPage?> find(KeptPageKey key) async => _pages[key]?.page;

  @override
  Future<void> keep(
    KeptPageKey key,
    KeptPage page, {
    required DateTime openedAt,
    required int limit,
  }) async {
    _pages[key] = (page: page, openedAt: openedAt);
    final latest = _pages.entries.toList()
      ..sort((a, b) => b.value.openedAt.compareTo(a.value.openedAt));
    for (final old in latest.skip(limit)) {
      _pages.remove(old.key);
    }
  }
}
