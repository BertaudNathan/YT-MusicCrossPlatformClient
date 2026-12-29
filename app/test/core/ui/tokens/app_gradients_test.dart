import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/contrast.dart';
import 'package:ytmusic_client/core/ui/tokens/app_gradients.dart';

void main() {
  for (final gradient in AppGradient.values) {
    test('should reach 7:1 contrast all along ${gradient.name}', () {
      for (var step = 0; step <= 10; step++) {
        final color = Color.lerp(gradient.start, gradient.end, step / 10)!;

        expect(
          contrastRatio(AppGradient.onGradient, color),
          greaterThanOrEqualTo(7),
          reason: 'step $step',
        );
      }
    });
  }
}
