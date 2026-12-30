import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/contrast.dart';
import 'package:ytmusic_client/core/ui/tokens/app_palette.dart';

const _minTextContrast = 4.5;

// WCAG 2.2 AA (1.4.11) : ce qui n'est pas du texte.
const _minShapeContrast = 3.0;

// WCAG 2.2 AAA (1.4.6) : ce que promet le contraste élevé.
const _highTextContrast = 7.0;

void main() {
  group('contrastRatio', () {
    test('should return 21 when comparing black and white', () {
      expect(
        contrastRatio(const Color(0xFF000000), const Color(0xFFFFFFFF)),
        closeTo(21, 0.01),
      );
    });

    test('should return 1 when both colors are identical', () {
      expect(
        contrastRatio(const Color(0xFF777777), const Color(0xFF777777)),
        closeTo(1, 0.001),
      );
    });
  });

  for (final (name, palette) in [
    ('light', AppPalette.light),
    ('dark', AppPalette.dark),
  ]) {
    group('$name palette', () {
      for (final (pairName, foreground, background) in palette.textPairs) {
        test('should reach 4.5:1 contrast for $pairName', () {
          expect(
            contrastRatio(foreground, background),
            greaterThanOrEqualTo(_minTextContrast),
          );
        });
      }
    });
  }

  for (final (name, palette) in [
    ('high contrast light', AppPalette.highContrastLight),
    ('high contrast dark', AppPalette.highContrastDark),
  ]) {
    group('$name palette', () {
      for (final (pairName, foreground, background) in palette.textPairs) {
        test('should reach 7:1 contrast for $pairName', () {
          expect(
            contrastRatio(foreground, background),
            greaterThanOrEqualTo(_highTextContrast),
          );
        });
      }
    });
  }

  for (final palette in AppPalette.values) {
    for (final (pairName, color, background) in palette.shapePairs) {
      test('should reach 3:1 for $pairName in ${palette.name}', () {
        expect(
          contrastRatio(color, background),
          greaterThanOrEqualTo(_minShapeContrast),
        );
      });
    }
  }
}
