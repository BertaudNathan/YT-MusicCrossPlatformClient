import 'package:ytmusic_client/core/domain/failure.dart';

/// Raisons pour lesquelles l'espace local d'un compte ne s'ouvre pas.
final class SpaceFailure extends Failure {
  const new _(super.code);

  /// Identifiant ou clé d'espace mal formés (donnée relue corrompue).
  static const invalid = SpaceFailure._('space_invalid');

  /// Stockage sécurisé ou disque inaccessibles.
  static const storage = SpaceFailure._('space_storage');

  /// La clé n'ouvre pas la base de l'espace (clé perdue ou remplacée) : les
  /// données ne sont plus lisibles.
  static const unreadable = SpaceFailure._('space_unreadable');

  /// Pas de base chiffrée sur cette plateforme (web en 0.2, ADR 0006).
  static const unsupported = SpaceFailure._('space_unsupported');

  /// La bibliothèque SQLite chargée ne chiffre pas : la base n'est pas
  /// ouverte, jamais de données en clair (ADR 0006).
  static const unencrypted = SpaceFailure._('space_unencrypted');
}
