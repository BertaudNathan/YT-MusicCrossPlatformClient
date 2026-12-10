import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';

/// Espaces locaux des comptes de l'appareil (US-AUTH-07, ADR 0006).
abstract interface class AccountSpaces {
  /// Espace du compte [account] : le même à chaque connexion de ce compte,
  /// créé au premier besoin, distinct de celui de tout autre compte.
  Future<Result<AccountSpace, SpaceFailure>> spaceOf(AccountId account);
}
