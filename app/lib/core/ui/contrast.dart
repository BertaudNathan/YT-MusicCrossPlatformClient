import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Rapport de contraste WCAG 2.x entre deux couleurs opaques (de 1 à 21).
double contrastRatio(Color a, Color b) {
  final luminanceA = a.computeLuminance();
  final luminanceB = b.computeLuminance();
  final lighter = math.max(luminanceA, luminanceB);
  final darker = math.min(luminanceA, luminanceB);
  return (lighter + 0.05) / (darker + 0.05);
}
