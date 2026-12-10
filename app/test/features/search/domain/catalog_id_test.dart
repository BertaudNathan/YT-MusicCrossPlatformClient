import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';

bool _accepts(CatalogKind kind, String raw) =>
    CatalogId.create(kind, raw) is Success<CatalogId, SearchFailure>;

void main() {
  for (final (kind, valid, invalid) in [
    (CatalogKind.track, 'khnokW3Mw24', 'khnokW3Mw2'),
    (CatalogKind.album, 'MPREb_K8qWMWVqXGi', 'K8qWMWVqXGi'),
    (CatalogKind.artist, 'UCRr1xG_2WIDs18a6cIiCxeA', 'UCRr1xG'),
    (CatalogKind.playlist, 'PLGfGJFH5ltY8', 'P'),
  ]) {
    test('should accept a well-formed ${kind.name} id', () {
      expect(_accepts(kind, valid), isTrue);
    });

    test('should refuse a malformed ${kind.name} id', () {
      expect(_accepts(kind, invalid), isFalse);
      expect(_accepts(kind, '$valid/../x'), isFalse);
    });
  }

  test('should tell ids of different kinds apart', () {
    final track = CatalogId.create(CatalogKind.track, 'khnokW3Mw24');
    final same = CatalogId.create(CatalogKind.track, 'khnokW3Mw24');

    expect(
      track.fold((id) => id, (_) => null),
      same.fold((id) => id, (_) => null),
    );
    expect(track.fold((id) => id.value, (_) => null), 'khnokW3Mw24');
  });

  test('should compare ids by kind and value', () {
    CatalogId id(CatalogKind kind, String raw) => CatalogId.create(
      kind,
      raw,
    ).fold((id) => id, (f) => throw StateError(f.code));
    final track = id(CatalogKind.track, 'khnokW3Mw24');

    expect(track, id(CatalogKind.track, 'khnokW3Mw24'));
    expect(track.hashCode, id(CatalogKind.track, 'khnokW3Mw24').hashCode);
    expect(track, isNot(id(CatalogKind.playlist, 'khnokW3Mw24')));
    expect(track.toString(), 'CatalogId(track, khnokW3Mw24)');
  });
}
