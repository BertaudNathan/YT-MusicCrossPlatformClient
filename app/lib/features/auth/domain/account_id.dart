import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';

const _maxLength = 255;
final _whitespace = RegExp(r'\s');

/// Identifiant de compte vide, trop long ou contenant des espaces.
final class InvalidAccountIdFailure extends Failure {
  const new() : super('invalid_account_id');
}

/// Identifiant stable d'un compte Google ou d'un compte de marque.
///
/// Donnée personnelle : jamais affichée dans les journaux (voir
/// docs/conventions/rgpd.md), d'où un [toString] masqué.
@immutable
final class AccountId {
  const new _(this.value);

  /// Valide un identifiant venant de l'extérieur (Google, stockage).
  static Result<AccountId, InvalidAccountIdFailure> create(String raw) {
    final value = raw.trim();
    final isValid =
        value.isNotEmpty &&
        value.length <= _maxLength &&
        !_whitespace.hasMatch(value);
    return isValid
        ? Success(AccountId._(value))
        : const Err(InvalidAccountIdFailure());
  }

  /// Identifiant brut, réservé à l'infrastructure (dérivation HMAC, requêtes).
  final String value;

  @override
  bool operator ==(Object other) => other is AccountId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'AccountId(***)';
}
