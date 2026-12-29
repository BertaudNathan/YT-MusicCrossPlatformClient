import 'package:material_ui/material_ui.dart';

/// Fonds colorés des pages festives (rétrospective), les mêmes dans tous les
/// thèmes. Tout leur long, [onGradient] y atteint 7:1, ce que promet aussi
/// le contraste élevé : vérifié par les tests.
enum AppGradient {
  aurora(Color(0xFF6A1B9A), Color(0xFFA01050)),
  ocean(Color(0xFF1A3FA8), Color(0xFF00596B)),
  sunset(Color(0xFFA3123F), Color(0xFF8A3A00)),
  forest(Color(0xFF00594C), Color(0xFF3A2C9E));

  new(this.start, this.end);

  /// Texte et pictogrammes posés dessus.
  static const onGradient = Color(0xFFFFFFFF);

  final Color start;
  final Color end;

  /// Dégradé en diagonale.
  Gradient get gradient => LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [start, end],
  );
}
