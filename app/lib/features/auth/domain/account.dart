import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';

const _maxNameLength = 100;

/// Nom de compte vide ou trop long.
final class InvalidAccountNameFailure extends Failure {
  const new() : super('invalid_account_name');
}

/// Nom affiché d'un compte, pour choisir entre plusieurs comptes.
///
/// Donnée personnelle : [toString] masqué (docs/conventions/rgpd.md).
@immutable
final class AccountName {
  const new _(this.value);

  /// Valide un nom venant de Google.
  static Result<AccountName, InvalidAccountNameFailure> create(String raw) {
    final value = raw.trim();
    final isValid = value.isNotEmpty && value.length <= _maxNameLength;
    return isValid
        ? Success(AccountName._(value))
        : const Err(InvalidAccountNameFailure());
  }

  /// Nom à afficher.
  final String value;

  @override
  bool operator ==(Object other) =>
      other is AccountName && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'AccountName(***)';
}

/// Compte YouTube Music connecté (glossaire : Account).
///
/// Entité : l'égalité ne dépend que de [id], le nom pouvant changer.
@immutable
final class Account {
  const new({required this.id, required this.name});

  /// Identité du compte.
  final AccountId id;

  /// Nom affiché.
  final AccountName name;

  @override
  bool operator ==(Object other) => other is Account && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Account(***)';
}
