import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';

int _hi(int value) => value >> 8 & 0xFF;
int _lo(int value) => value & 0xFF;

/// En-tête PNG minimal : signature puis bloc IHDR.
Uint8List _png(int width, int height, {int padding = 0}) => Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // signature
  0, 0, 0, 13, 0x49, 0x48, 0x44, 0x52, // IHDR
  0, 0, _hi(width), _lo(width), 0, 0, _hi(height), _lo(height),
  8, 6, 0, 0, 0,
  ...List.filled(padding, 0),
]);

/// En-tête JPEG minimal : SOI, un segment APP0, puis SOF0.
Uint8List _jpeg(int width, int height) => Uint8List.fromList([
  0xFF, 0xD8, // SOI
  0xFF, 0xE0, 0, 16, ...List.filled(14, 0), // APP0
  0xFF, 0xC0, 0, 17, 8, _hi(height), _lo(height), _hi(width), _lo(width),
  3, ...List.filled(9, 0),
  0xFF, 0xDA, 0, 4, 1, 2, 0xFF, 0xD9, // SOS, puis EOI
]);

PlaylistFieldFailure? _failure(Uint8List bytes) =>
    PlaylistImage.create(bytes).fold((_) => null, (failure) => failure);

void main() {
  test('should accept a square PNG and say its type', () {
    final image = PlaylistImage.create(_png(800, 800));

    expect(image.fold((i) => i.mimeType, (_) => null), 'image/png');
  });

  test('should accept a square JPEG and say its type', () {
    final image = PlaylistImage.create(_jpeg(1200, 1200));

    expect(image.fold((i) => i.mimeType, (_) => null), 'image/jpeg');
  });

  test('should accept a nearly square image, within 5 %', () {
    expect(_failure(_png(1000, 960)), isNull);
    expect(_failure(_jpeg(1000, 940)), PlaylistFieldFailure.imageNotSquare);
  });

  test('should send no EXIF, so no place where the photo was taken', () {
    final withExif = Uint8List.fromList([
      0xFF, 0xD8, //
      0xFF, 0xE1, 0, 8, 0x45, 0x78, 0x69, 0x66, 0, 0, // APP1 « Exif »
      ...Uint8List.sublistView(_jpeg(700, 700), 2),
    ]);

    final image = PlaylistImage.create(withExif);

    final bytes = image.fold((i) => i.bytes, (_) => Uint8List(0));
    expect(bytes, isNot(contains(0xE1)));
    expect(bytes.length, withExif.length - 10);
  });

  test('should refuse anything but PNG and JPEG', () {
    final gif = Uint8List.fromList('GIF89a'.codeUnits + List.filled(20, 0));

    expect(_failure(gif), PlaylistFieldFailure.imageFormat);
    expect(_failure(Uint8List(0)), PlaylistFieldFailure.imageFormat);
  });

  test('should refuse a cut header', () {
    final cut = Uint8List.sublistView(_jpeg(500, 500), 0, 12);

    expect(_failure(cut), PlaylistFieldFailure.imageFormat);
  });

  test('should refuse an image over 2 MiB', () {
    expect(
      _failure(_png(500, 500, padding: 2 * 1024 * 1024)),
      PlaylistFieldFailure.imageTooLarge,
    );
  });
}
