import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/infrastructure/space_database_opener.dart';

/// Web : pas de base chiffrée vérifiée en 0.2, donc aucune base (ADR 0006).
SpaceDatabaseOpener platformSpaceDatabaseOpener(Clock clock) =>
    const _UnsupportedOpener();

final class _UnsupportedOpener implements SpaceDatabaseOpener {
  const new();

  @override
  Future<Result<SpaceDatabase, SpaceFailure>> open(AccountSpace space) async =>
      const Err(SpaceFailure.unsupported);
}
