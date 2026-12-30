import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/domain/space_files.dart';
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

/// Web : aucun fichier d'espace, donc rien à mesurer ni à supprimer.
SpaceFiles platformSpaceFiles() => const _NoSpaceFiles();

final class _NoSpaceFiles implements SpaceFiles {
  const new();

  @override
  Future<List<StoredSpace>> list() async => const [];

  @override
  Future<int?> sizeOf(SpaceId id) async => null;

  @override
  Future<Result<SpaceId, SpaceFailure>> delete(SpaceId id) async => Success(id);
}
