import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_image_picker.dart';

final class _Picker extends Mock implements ImagePicker;

void main() {
  late _Picker picker;

  Future<XFile?> pick() => picker.pickImage(
    source: any(named: 'source'),
    maxWidth: any(named: 'maxWidth'),
    maxHeight: any(named: 'maxHeight'),
    imageQuality: any(named: 'imageQuality'),
    requestFullMetadata: any(named: 'requestFullMetadata'),
  );

  setUpAll(() => registerFallbackValue(ImageSource.gallery));
  setUp(() => picker = _Picker());

  test('should give the bytes of the chosen image', () async {
    final bytes = Uint8List.fromList([1, 2, 3]);
    when(pick).thenAnswer((_) async => XFile.fromData(bytes));

    expect(await PlaylistImagePicker(picker)(), bytes);
  });

  test('should open the gallery, without asking for location data', () async {
    when(pick).thenAnswer((_) async => null);

    await PlaylistImagePicker(picker)();

    verify(
      () => picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: PlaylistImagePicker.maxSide,
        maxHeight: PlaylistImagePicker.maxSide,
        imageQuality: PlaylistImagePicker.quality,
        requestFullMetadata: false,
      ),
    ).called(1);
  });

  test('should give nothing when choosing is cancelled', () async {
    when(pick).thenAnswer((_) async => null);

    expect(await PlaylistImagePicker(picker)(), isNull);
  });

  test('should give nothing when the photos cannot be opened', () async {
    when(pick).thenThrow(PlatformException(code: 'photo_access_denied'));

    expect(await PlaylistImagePicker(picker)(), isNull);
  });
}
