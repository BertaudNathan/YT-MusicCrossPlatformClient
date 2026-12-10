import 'dart:convert';

import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';

final _spaceIdPattern = RegExp(r'^[0-9a-f]{64}$');
const _keyLength = 32;

/// Identifiant d'un espace local : HMAC-SHA256 de l'identifiant du compte,
/// en hexadécimal. Ne révèle pas le compte ; sert de nom de dossier.
@immutable
final class SpaceId {
  const new _(this.value);

  /// Valide un identifiant relu ou dérivé (64 caractères hexadécimaux).
  static Result<SpaceId, SpaceFailure> create(String raw) =>
      _spaceIdPattern.hasMatch(raw)
      ? Success(SpaceId._(raw))
      : const Err(SpaceFailure.invalid);

  final String value;

  @override
  bool operator ==(Object other) => other is SpaceId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'SpaceId($value)';
}

/// Clé de chiffrement d'un espace (256 bits). Secret : jamais affichée.
@immutable
final class SpaceKey {
  const new _(this.bytes);

  /// Valide une clé de 32 octets ; la liste est copiée.
  static Result<SpaceKey, SpaceFailure> create(List<int> bytes) =>
      bytes.length == _keyLength
      ? Success(SpaceKey._(List.unmodifiable(bytes)))
      : const Err(SpaceFailure.invalid);

  final List<int> bytes;

  /// Clé encodée en base64url sans remplissage : utilisable telle quelle
  /// entre apostrophes dans `PRAGMA key`.
  String get passphrase => base64Url.encode(bytes).replaceAll('=', '');

  @override
  bool operator ==(Object other) =>
      other is SpaceKey && _sameBytes(other.bytes, bytes);

  @override
  int get hashCode => Object.hashAll(bytes);

  @override
  String toString() => 'SpaceKey(***)';
}

/// Espace local d'un compte : sa base chiffrée et ses fichiers (ADR 0006).
@immutable
final class AccountSpace {
  const new({required this.id, required this.key});

  final SpaceId id;
  final SpaceKey key;

  @override
  bool operator ==(Object other) =>
      other is AccountSpace && other.id == id && other.key == key;

  @override
  int get hashCode => Object.hash(id, key);

  @override
  String toString() => 'AccountSpace(***)';
}

bool _sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
