import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

const _android = 'android/app/src/main/res';
const _ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
const _macos = 'macos/Runner/Assets.xcassets/AppIcon.appiconset';

/// Toutes les icônes PNG de l'app, avec leur côté attendu en pixels.
const _icons = {
  '$_android/mipmap-mdpi/ic_launcher.png': 48,
  '$_android/mipmap-hdpi/ic_launcher.png': 72,
  '$_android/mipmap-xhdpi/ic_launcher.png': 96,
  '$_android/mipmap-xxhdpi/ic_launcher.png': 144,
  '$_android/mipmap-xxxhdpi/ic_launcher.png': 192,
  '$_android/mipmap-mdpi/ic_launcher_foreground.png': 108,
  '$_android/mipmap-hdpi/ic_launcher_foreground.png': 162,
  '$_android/mipmap-xhdpi/ic_launcher_foreground.png': 216,
  '$_android/mipmap-xxhdpi/ic_launcher_foreground.png': 324,
  '$_android/mipmap-xxxhdpi/ic_launcher_foreground.png': 432,
  '$_ios/Icon-App-20x20@1x.png': 20,
  '$_ios/Icon-App-20x20@2x.png': 40,
  '$_ios/Icon-App-20x20@3x.png': 60,
  '$_ios/Icon-App-29x29@1x.png': 29,
  '$_ios/Icon-App-29x29@2x.png': 58,
  '$_ios/Icon-App-29x29@3x.png': 87,
  '$_ios/Icon-App-40x40@1x.png': 40,
  '$_ios/Icon-App-40x40@2x.png': 80,
  '$_ios/Icon-App-40x40@3x.png': 120,
  '$_ios/Icon-App-60x60@2x.png': 120,
  '$_ios/Icon-App-60x60@3x.png': 180,
  '$_ios/Icon-App-76x76@1x.png': 76,
  '$_ios/Icon-App-76x76@2x.png': 152,
  '$_ios/Icon-App-83.5x83.5@2x.png': 167,
  '$_ios/Icon-App-1024x1024@1x.png': 1024,
  '$_macos/app_icon_16.png': 16,
  '$_macos/app_icon_32.png': 32,
  '$_macos/app_icon_64.png': 64,
  '$_macos/app_icon_128.png': 128,
  '$_macos/app_icon_256.png': 256,
  '$_macos/app_icon_512.png': 512,
  '$_macos/app_icon_1024.png': 1024,
  'linux/runner/resources/app_icon.png': 256,
  'web/favicon.png': 32,
  'web/icons/Icon-192.png': 192,
  'web/icons/Icon-512.png': 512,
  'web/icons/Icon-maskable-192.png': 192,
  'web/icons/Icon-maskable-512.png': 512,
};

Future<ui.Image> _decode(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  return (await codec.getNextFrame()).image;
}

/// Couleur (rouge, vert, bleu, opacité) du pixel placé à [x] et [y], entre 0
/// et 1.
Future<List<int>> _pixel(ui.Image image, double x, double y) async {
  final data = (await image.toByteData())!;
  final column = (x * (image.width - 1)).round();
  final row = (y * (image.height - 1)).round();
  final start = (row * image.width + column) * 4;
  return data.buffer.asUint8List(start, 4);
}

void main() {
  for (final MapEntry(key: path, value: side) in _icons.entries) {
    test('should draw the app logo in $path', () async {
      final image = await _decode(path);

      expect((image.width, image.height), (side, side));
      // Moitié gauche du disque : rouge plein, à toutes les tailles.
      final [red, green, blue, alpha] = await _pixel(image, 0.24, 0.5);
      expect(red, greaterThan(240));
      expect(green, lessThan(20));
      expect(blue, inInclusiveRange(30, 70));
      expect(alpha, 255);
    });

    // En dessous, les traits sont trop fins pour viser un pixel.
    test('should keep the hole of the disc clear in $path', () async {
      final image = await _decode(path);

      final [_, green, _, alpha] = await _pixel(image, 0.365, 0.5);
      expect(green > 200 || alpha < 10, isTrue);
    }, skip: side < 48);
  }

  // L'App Store refuse une icône qui a une couche de transparence.
  test('should keep the iOS icons opaque', () {
    final icons = _icons.keys.where((path) => path.startsWith(_ios));
    final colorTypes = {
      for (final path in icons) File(path).readAsBytesSync()[25],
    };

    expect(colorTypes, {2});
  });

  test('should let Android shape and tint the icon', () {
    final xml = File('$_android/mipmap-anydpi-v26/ic_launcher.xml')
        .readAsStringSync();

    expect(xml, contains('<background android:drawable="@color/'));
    expect(xml, contains('<foreground android:drawable="@mipmap/'));
    expect(xml, contains('<monochrome android:drawable="@mipmap/'));
  });

  test('should give Windows one icon per display size', () {
    final bytes = File('windows/runner/resources/app_icon.ico')
        .readAsBytesSync();
    final header = ByteData.sublistView(bytes);
    final sides = [
      for (var i = 0; i < header.getUint16(4, Endian.little); i++)
        header.getUint8(6 + i * 16),
    ];

    // 0 vaut 256 dans ce format.
    expect(sides, containsAll([16, 24, 32, 48, 0]));
  });

  test('should show the icon in the Linux window', () {
    expect(
      File('linux/runner/my_application.cc').readAsStringSync(),
      contains('gtk_window_set_icon_from_file'),
    );
    expect(
      File('linux/CMakeLists.txt').readAsStringSync(),
      contains('runner/resources/app_icon.png'),
    );
  });

  // iOS peint en noir la transparence d'une icône d'écran d'accueil.
  test('should give iOS an opaque icon for the web app', () {
    expect(
      File('web/index.html').readAsStringSync(),
      contains('rel="apple-touch-icon" href="icons/Icon-maskable-192.png"'),
    );
  });
}
