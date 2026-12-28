import 'package:material_ui/material_ui.dart';

/// Durées des animations du design system. Toutes passent par [of], qui
/// les annule quand l'utilisateur réduit les animations (accessibilite.md).
abstract final class AppDurations {
  /// Ouverture ou fermeture d'un panneau.
  static const panel = Duration(milliseconds: 250);

  /// [duration], ou rien si les animations sont réduites.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
