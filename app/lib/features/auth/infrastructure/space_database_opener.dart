import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';

/// Ouvre la base chiffrée d'un espace de compte (ADR 0006).
abstract interface class SpaceDatabaseOpener {
  /// Base de [space], ouverte avec sa clé ; à fermer pour verrouiller
  /// l'espace.
  Future<Result<SpaceDatabase, SpaceFailure>> open(AccountSpace space);
}
