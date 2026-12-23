import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:ytmusic_client/features/library/infrastructure/square_image_cropper.dart';

/// Photo de [width] × [height], à gauche rouge et à droite bleue, avec une
/// orientation EXIF et un lieu de prise de vue.
Uint8List _photo(int width, int height, {int orientation = 1}) {
  final image = img.Image(width: width, height: height);
  for (final pixel in image) {
    pixel
      ..r = pixel.x < width / 2 ? 255 : 0
      ..b = pixel.x < width / 2 ? 0 : 255;
  }
  image.exif.imageIfd
    ..orientation = orientation
    ..['Artist'] = img.IfdValueAscii('Lea');
  return img.encodeJpg(image);
}

void main() {
  const cropper = SquareImageCropper(maxPreparedSide: 400, maxSide: 100);

  test('should prepare the photo upright and small enough to show', () async {
    final prepared = await cropper.prepare(_photo(800, 400));

    expect((prepared?.width, prepared?.height), (400, 200));
  });

  test('should turn a photo as its orientation says', () async {
    final prepared = await cropper.prepare(_photo(300, 200, orientation: 6));

    expect((prepared?.width, prepared?.height), (200, 300));
  });

  test('should prepare nothing from what is not an image', () async {
    expect(await cropper.prepare(Uint8List.fromList([1, 2, 3])), isNull);
  });

  test('should cut the chosen square into a small JPEG, no metadata', () async {
    final prepared = await cropper.prepare(_photo(400, 200));

    final bytes = await cropper.crop(prepared!, (left: 200, top: 0, side: 200));

    final result = img.decodeJpg(bytes!)!;
    expect((result.width, result.height), (100, 100));
    final middle = result.getPixel(50, 50);
    expect(middle.r, lessThan(40));
    expect(middle.b, greaterThan(215));
    expect(result.exif.isEmpty, isTrue);
  });

  test('should keep a square inside the image', () async {
    final prepared = await cropper.prepare(_photo(200, 100));

    final bytes = await cropper.crop(prepared!, (left: 150, top: 20, side: 90));

    final result = img.decodeJpg(bytes!)!;
    expect(result.width, result.height);
  });
}
