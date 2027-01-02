import 'package:material_ui/material_ui.dart';

/// Durées des animations du design system. Toutes passent par [of], qui
/// les annule quand l'utilisateur réduit les animations (accessibilite.md).
abstract final class AppDurations {
  /// Ouverture ou fermeture d'un panneau.
  static const panel = Duration(milliseconds: 250);

  /// Passage d'une carte à la suivante.
  static const page = Duration(milliseconds: 400);

  /// Arrivée d'un élément (`Entrance`), et attente entre deux arrivées.
  static const entrance = Duration(milliseconds: 600);
  static const stagger = Duration(milliseconds: 120);

  /// Nombre qui monte jusqu'à sa valeur.
  static const countUp = Duration(milliseconds: 1400);

  /// Répit laissé à qui vient de faire défiler, avant de reprendre le suivi.
  static const handsOff = Duration(seconds: 4);

  /// [duration], ou rien si les animations sont réduites.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
