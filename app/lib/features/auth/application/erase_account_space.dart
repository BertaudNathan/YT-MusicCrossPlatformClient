import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/account_spaces.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/domain/space_files.dart';

/// Efface l'espace local d'un compte (droit à l'effacement, US-AUTH-05) :
/// la clé d'abord, qui rend la base illisible même si un fichier résiste,
/// puis les fichiers (ADR 0006). La base doit être fermée.
final class EraseAccountSpace {
  const new(this._spaces, this._files);

  final AccountSpaces _spaces;
  final SpaceFiles _files;

  Future<Result<SpaceId, SpaceFailure>> call(AccountId account) async {
    final space = await _spaces.spaceOf(account);
    return switch (space) {
      Err(:final failure) => Err(failure),
      Success(value: AccountSpace(:final id)) => await eraseSpace(
        _spaces,
        _files,
        id,
      ),
    };
  }
}

/// Efface la clé de l'espace [id], puis ses fichiers, dans cet ordre. S'il en
/// reste, l'espace est noté à supprimer : la prochaine purge réessaie.
Future<Result<SpaceId, SpaceFailure>> eraseSpace(
  AccountSpaces spaces,
  SpaceFiles files,
  SpaceId id,
) async {
  if (await spaces.forget(id) case Err(:final failure)) return Err(failure);
  final deleted = await files.delete(id);
  if (deleted is Success) await spaces.release(id);
  return deleted;
}

/// Place occupée par l'espace local d'un compte, affichée avant de proposer
/// de l'effacer ; `null` si elle est inconnue ou sans objet.
final class MeasureAccountSpace {
  const new(this._spaces, this._files);

  final AccountSpaces _spaces;
  final SpaceFiles _files;

  Future<int?> call(AccountId account) async =>
      switch (await _spaces.spaceOf(account)) {
        Success(value: AccountSpace(:final id)) => await _files.sizeOf(id),
        Err() => null,
      };
}
