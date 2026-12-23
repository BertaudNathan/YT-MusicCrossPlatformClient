import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/domain/image_metadata.dart';

List<int> _segment(int marker, List<int> data) => [
  0xFF,
  marker,
  (data.length + 2) >> 8,
  (data.length + 2) & 0xFF,
  ...data,
];

List<int> _chunk(String type, List<int> data) => [
  0, 0, data.length >> 8, data.length & 0xFF, //
  ...ascii.encode(type),
  ...data,
  0, 0, 0, 0, // CRC, non vérifié ici
];

const _pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
final List<int> _gps = ascii.encode('GPS 48.85N 2.35E');

void main() {
  test('should drop the EXIF and comments of a JPEG, keep the picture', () {
    final scan = [0xFF, 0xDA, 0, 4, 1, 2, 0x11, 0x22, 0xFF, 0xD9];
    final jpeg = Uint8List.fromList([
      0xFF, 0xD8, //
      ..._segment(0xE0, ascii.encode('JFIF\u0000')),
      ..._segment(0xE1, [...ascii.encode('Exif\u0000\u0000'), ..._gps]),
      ..._segment(0xE2, ascii.encode('ICC_PROFILE')),
      ..._segment(0xED, ascii.encode('Photoshop 3.0')),
      ..._segment(0xFE, ascii.encode('taken at home')),
      ..._segment(0xC0, [8, 0, 10, 0, 10, 1, 1, 0x11, 0]),
      ...scan,
    ]);

    final clean = withoutMetadata(jpeg);

    expect(clean, [
      0xFF, 0xD8, //
      ..._segment(0xE0, ascii.encode('JFIF\u0000')),
      ..._segment(0xE2, ascii.encode('ICC_PROFILE')),
      ..._segment(0xC0, [8, 0, 10, 0, 10, 1, 1, 0x11, 0]),
      ...scan,
    ]);
  });

  test('should drop the text and EXIF chunks of a PNG', () {
    final header = _chunk('IHDR', List.filled(13, 1));
    final pixels = _chunk('IDAT', [1, 2, 3]);
    final end = _chunk('IEND', []);
    final png = Uint8List.fromList([
      ..._pngSignature,
      ...header,
      ..._chunk('eXIf', _gps),
      ..._chunk('tEXt', ascii.encode('Author\u0000Lea')),
      ..._chunk('iTXt', ascii.encode('XML:com.adobe.xmp')),
      ..._chunk('zTXt', [1]),
      ..._chunk('tIME', List.filled(7, 0)),
      ...pixels,
      ...end,
    ]);

    expect(withoutMetadata(png), [
      ..._pngSignature,
      ...header,
      ...pixels,
      ...end,
    ]);
  });

  test('should leave alone what it cannot read', () {
    final cut = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE1, 0x40]);

    expect(withoutMetadata(cut), cut);
  });
}
