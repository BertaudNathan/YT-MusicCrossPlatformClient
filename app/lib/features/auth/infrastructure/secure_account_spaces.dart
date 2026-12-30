import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/account_spaces.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';

const _secretLength = 32;

/// Espaces dérivés et clés gardées dans le stockage sécurisé (ADR 0006).
///
/// `SpaceId` = HMAC-SHA256(sel de l'appareil, identifiant du compte) : sans le
/// sel, un dossier d'espace ne peut pas être relié à un compte.
final class SecureAccountSpaces implements AccountSpaces {
  const new(this._storage);

  final FlutterSecureStorage _storage;

  static const _saltName = 'spaces.salt.v1';
  static String _keyName(SpaceId id) => 'spaces.key.v1.${id.value}';
  static String _yearsName(SpaceId id) => 'spaces.kept_years.v1.${id.value}';

  @override
  Future<Result<SpaceId, SpaceFailure>> forget(SpaceId id) async {
    try {
      await _storage.delete(key: _keyName(id));
    } on Exception {
      return const Err(SpaceFailure.storage);
    }
    await keepFor(id, 0);
    return Success(id);
  }

  @override
  Future<void> release(SpaceId id) async {
    try {
      await _storage.delete(key: _yearsName(id));
    } on Exception {
      return;
    }
  }

  @override
  Future<int?> keptYears(SpaceId id) async {
    try {
      final years = int.tryParse(
        await _storage.read(key: _yearsName(id)) ?? '',
      );
      return years != null && years >= 0 ? years : null;
    } on Exception {
      return null;
    }
  }

  @override
  Future<void> keepFor(SpaceId id, int years) async {
    try {
      await _storage.write(key: _yearsName(id), value: '$years');
    } on Exception {
      return;
    }
  }

  @override
  Future<Result<AccountSpace, SpaceFailure>> spaceOf(AccountId account) async {
    try {
      final salt = await _readOrCreate(_saltName);
      if (salt == null || salt.length != _secretLength) {
        return const Err(SpaceFailure.invalid);
      }
      final id = await _derive(salt, account);
      final key = SpaceKey.create(await _readOrCreate(_keyName(id)) ?? []);
      return key.fold<Result<AccountSpace, SpaceFailure>>(
        (key) => Success(AccountSpace(id: id, key: key)),
        Err.new,
      );
    } on Exception {
      return const Err(SpaceFailure.storage);
    }
  }

  /// Secret relu, ou créé (256 bits aléatoires) s'il n'existe pas encore ;
  /// `null` s'il est illisible : jamais remplacé, les données en dépendent.
  Future<List<int>?> _readOrCreate(String name) async {
    final stored = await _storage.read(key: name);
    if (stored == null) {
      final random = Random.secure();
      final secret = List<int>.generate(
        _secretLength,
        (_) => random.nextInt(256),
      );
      await _storage.write(key: name, value: base64Url.encode(secret));
      return secret;
    }
    try {
      return base64Url.decode(stored);
    } on FormatException {
      return null;
    }
  }

  Future<SpaceId> _derive(List<int> salt, AccountId account) async {
    final mac = await Hmac.sha256().calculateMac(
      utf8.encode(account.value),
      secretKey: SecretKey(salt),
    );
    final hex = mac.bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    return SpaceId.create(hex)
        .fold<SpaceId>((id) => id, (f) => throw StateError(f.code));
  }
}
