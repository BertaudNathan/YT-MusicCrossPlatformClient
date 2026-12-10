import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';

/// Fichiers d'un espace de compte sur l'appareil : base et téléchargements.
abstract interface class SpaceFiles {
  /// Octets occupés par l'espace, ou `null` quand la plateforme n'en garde
  /// aucun (web en 0.2).
  Future<int?> sizeOf(SpaceId id);

  /// Supprime tous les fichiers de l'espace [id] ; réussit aussi s'il n'en a
  /// aucun.
  Future<Result<SpaceId, SpaceFailure>> delete(SpaceId id);
}
