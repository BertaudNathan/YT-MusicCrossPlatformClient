import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';

bool _accepts(LibraryItemKind kind, String raw) =>
    LibraryId.create(kind, raw) is Success<LibraryId, LibraryFailure>;

void main() {
  for (final (kind, valid, invalid) in [
    (LibraryItemKind.track, '5NV6Rdv1a3I', '5NV6Rdv1a3'),
    (LibraryItemKind.playlist, 'PLGfGJFH5ltY8', 'P'),
    (LibraryItemKind.album, 'MPREb_bHfHGoy7vuv', 'OLAK5uy_x'),
    (LibraryItemKind.artist, 'UC_kRDKYrUlrbtrSiyu5Tflg', 'UCshort'),
  ]) {
    test('should accept a well-formed ${kind.name} id', () {
      expect(_accepts(kind, valid), isTrue);
    });

    test('should refuse a malformed ${kind.name} id', () {
      expect(_accepts(kind, invalid), isFalse);
      expect(_accepts(kind, '$valid/../x'), isFalse);
    });
  }

  test('should report a malformed id as an unexpected answer', () {
    final created = LibraryId.create(LibraryItemKind.track, 'nope');

    expect(created, isA<Err<LibraryId, LibraryFailure>>());
    expect(
      (created as Err<LibraryId, LibraryFailure>).failure,
      LibraryFailure.unexpected,
    );
  });

  test('should tell ids apart by kind and value', () {
    LibraryId id(LibraryItemKind kind, String raw) => LibraryId.create(
      kind,
      raw,
    ).fold((v) => v, (f) => throw StateError(f.code));

    expect(
      id(LibraryItemKind.track, '5NV6Rdv1a3I'),
      id(LibraryItemKind.track, '5NV6Rdv1a3I'),
    );
    expect(
      id(LibraryItemKind.track, '5NV6Rdv1a3I').hashCode,
      id(LibraryItemKind.track, '5NV6Rdv1a3I').hashCode,
    );
    expect(
      id(LibraryItemKind.playlist, '5NV6Rdv1a3I'),
      isNot(id(LibraryItemKind.track, '5NV6Rdv1a3I')),
    );
    expect(
      id(LibraryItemKind.track, '5NV6Rdv1a3I').toString(),
      'LibraryId(track, 5NV6Rdv1a3I)',
    );
  });
}
