import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';

/// Espaces locaux des comptes de l'appareil (US-AUTH-07, ADR 0006).
abstract interface class AccountSpaces {
  /// Espace du compte [account] : le même à chaque connexion de ce compte,
  /// créé au premier besoin, distinct de celui de tout autre compte.
  Future<Result<AccountSpace, SpaceFailure>> spaceOf(AccountId account);

  /// Efface la clé de l'espace [id] : sa base devient illisible pour toujours,
  /// même si ses fichiers restent un temps sur le disque.
  /// L'espace n'est alors plus à garder ([keptYears] rend 0), jusqu'à
  /// [release].
  Future<Result<SpaceId, SpaceFailure>> forget(SpaceId id);

  /// Oublie le reste de l'espace [id], une fois ses fichiers supprimés.
  Future<void> release(SpaceId id);

  /// Années pendant lesquelles garder l'espace [id] s'il n'est pas rouvert,
  /// `null` si ce n'est pas connu, 0 s'il est à supprimer. Se lit sans ouvrir
  /// l'espace.
  Future<int?> keptYears(SpaceId id);

  /// Note qu'il faut garder l'espace [id] [years] années sans être rouvert ;
  /// un échec est sans conséquence, il sera noté à la prochaine ouverture.
  Future<void> keepFor(SpaceId id, int years);
}
