import 'package:material_ui/material_ui.dart';

/// Couleurs du design system. Aucune couleur ne doit être écrite en dur
/// ailleurs ; chaque paire texte/fond est vérifiée (≥ 4.5:1) par les tests.
enum AppPalette {
  light._(
    brightness: Brightness.light,
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF3F3F3),
    onBackground: Color(0xFF121212),
    onSurface: Color(0xFF121212),
    textSecondary: Color(0xFF5C5C5C),
    primary: Color(0xFFC4000F),
    track: Color(0xFF858585),
    onPrimary: Color(0xFFFFFFFF),
    error: Color(0xFFB00020),
    onError: Color(0xFFFFFFFF),
    danger: Color(0xFFE6003D),
    onDanger: Color(0xFFFFFFFF),
  ),
  dark._(
    brightness: Brightness.dark,
    background: Color(0xFF121212),
    surface: Color(0xFF1E1E1E),
    onBackground: Color(0xFFFFFFFF),
    onSurface: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFB3B3B3),
    primary: Color(0xFFFF6B63),
    track: Color(0xFF7D7D7D),
    onPrimary: Color(0xFF000000),
    error: Color(0xFFFF8A80),
    onError: Color(0xFF000000),
    danger: Color(0xFFFF3D5A),
    onDanger: Color(0xFF000000),
  ),

  /// Contraste élevé (US-SETTINGS-02) : chaque paire atteint 7:1.
  highContrastLight._(
    brightness: Brightness.light,
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF0F0F0),
    onBackground: Color(0xFF000000),
    onSurface: Color(0xFF000000),
    textSecondary: Color(0xFF2E2E2E),
    primary: Color(0xFF8A0008),
    track: Color(0xFF6B6B6B),
    onPrimary: Color(0xFFFFFFFF),
    error: Color(0xFF8B0000),
    onError: Color(0xFFFFFFFF),
    danger: Color(0xFFB00030),
    onDanger: Color(0xFFFFFFFF),
  ),
  highContrastDark._(
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF121212),
    onBackground: Color(0xFFFFFFFF),
    onSurface: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFE0E0E0),
    primary: Color(0xFFFF9A94),
    track: Color(0xFF949494),
    onPrimary: Color(0xFF000000),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF000000),
    danger: Color(0xFFFF7088),
    onDanger: Color(0xFF000000),
  );

  new _({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.onBackground,
    required this.onSurface,
    required this.textSecondary,
    required this.primary,
    required this.track,
    required this.onPrimary,
    required this.error,
    required this.onError,
    required this.danger,
    required this.onDanger,
  });

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color onBackground;
  final Color onSurface;
  final Color textSecondary;
  final Color primary;

  /// Partie d'une piste (curseur) qui n'est pas encore remplie.
  final Color track;
  final Color onPrimary;
  final Color error;
  final Color onError;

  /// Corbeilles : plus vif que [primary], pour ne pas s'y confondre.
  final Color danger;
  final Color onDanger;

  /// Paires (nom, texte, fond) devant respecter le contraste minimal.
  List<(String, Color, Color)> get textPairs => [
    ('onBackground/background', onBackground, background),
    ('onSurface/surface', onSurface, surface),
    ('textSecondary/background', textSecondary, background),
    ('textSecondary/surface', textSecondary, surface),
    ('onPrimary/primary', onPrimary, primary),
    ('primary/background', primary, background),
    ('onError/error', onError, error),
    ('onDanger/danger', onDanger, danger),
    ('danger/background', danger, background),
  ];

  /// Paires (nom, forme, fond) sans texte : au moins 3:1 (WCAG 1.4.11).
  List<(String, Color, Color)> get shapePairs => [
    ('track/background', track, background),
    ('track/surface', track, surface),
    ('primary/surface', primary, surface),
    // Les deux tons du contour de focus : l'un des deux tranche toujours.
    ('onBackground/background', onBackground, background),
    ('onBackground/surface', onBackground, surface),
  ];
}
