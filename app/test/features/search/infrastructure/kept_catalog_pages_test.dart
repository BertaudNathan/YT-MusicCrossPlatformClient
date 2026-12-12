import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/search/domain/kept_catalog_pages.dart';
import 'package:ytmusic_client/features/search/infrastructure/drift_kept_catalog_pages.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_kept_catalog_pages.dart';

final DateTime _t0 = DateTime.utc(2026, 12, 12, 10);

KeptPageKey _key(String id, {String language = 'fr'}) =>
    (kind: CatalogPageKind.album, id: id, languageCode: language);

KeptPage _page(String body) => (body: body, fetchedAt: _t0);

DateTime _at(int minutes) => _t0.add(Duration(minutes: minutes));

void _contract(Future<KeptCatalogPages> Function() open) {
  test('should keep nothing at first', () async {
    expect(await (await open()).find(_key('a')), isNull);
  });

  test('should give back the last page kept', () async {
    final kept = await open();

    await kept.keep(_key('a'), _page('{"v":1}'), openedAt: _at(0), limit: 10);
    await kept.keep(
      _key('a'),
      (body: '{"v":2}', fetchedAt: _at(5)),
      openedAt: _at(5),
      limit: 10,
    );

    final page = await kept.find(_key('a'));
    expect(page?.body, '{"v":2}');
    expect(page?.fetchedAt, _at(5));
  });

  test('should keep a page per kind and language', () async {
    final kept = await open();

    await kept.keep(_key('a'), _page('fr'), openedAt: _at(0), limit: 10);

    expect(await kept.find(_key('a', language: 'en')), isNull);
    expect(
      await kept.find((
        kind: CatalogPageKind.artist,
        id: 'a',
        languageCode: 'fr',
      )),
      isNull,
    );
  });

  test('should keep only the pages opened last', () async {
    final kept = await open();
    await kept.keep(_key('a'), _page('a'), openedAt: _at(0), limit: 2);
    await kept.keep(_key('b'), _page('b'), openedAt: _at(1), limit: 2);
    // Rouvrir « a » le garde ; « b » devient le plus ancien.
    await kept.keep(_key('a'), _page('a'), openedAt: _at(2), limit: 2);

    await kept.keep(_key('c'), _page('c'), openedAt: _at(3), limit: 2);

    expect(await kept.find(_key('a')), isNotNull);
    expect(await kept.find(_key('b')), isNull);
    expect(await kept.find(_key('c')), isNotNull);
  });
}

void main() {
  group('MemoryKeptCatalogPages', () {
    _contract(() async => MemoryKeptCatalogPages());
  });

  group('DriftKeptCatalogPages', () {
    _contract(() async {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      return DriftKeptCatalogPages(db);
    });

    test('should be read back with its time in UTC', () async {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final kept = DriftKeptCatalogPages(db);

      await kept.keep(_key('a'), _page('a'), openedAt: _at(0), limit: 10);

      expect((await kept.find(_key('a')))?.fetchedAt.isUtc, isTrue);
    });
  });
}
