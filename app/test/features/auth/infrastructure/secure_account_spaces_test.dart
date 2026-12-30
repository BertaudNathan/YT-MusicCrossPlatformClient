import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/infrastructure/secure_account_spaces.dart';

AccountId _account(String raw) =>
    AccountId.create(raw).fold((id) => id, (f) => throw StateError(f.code));

final AccountId _lea = _account('UCleaChannel123');
final AccountId _sam = _account('UCsamChannel456');
final _salt = List<int>.generate(32, (i) => i + 1);

Future<AccountSpace> _spaceOf(AccountId account) async =>
    (await const SecureAccountSpaces(FlutterSecureStorage()).spaceOf(account))
        .fold<AccountSpace>((space) => space, (f) => throw StateError(f.code));

Future<SpaceFailure?> _failureOf(SecureAccountSpaces spaces) async =>
    (await spaces.spaceOf(_lea)).fold<SpaceFailure?>((_) => null, (f) => f);

/// Stockage qui échoue, comme un trousseau verrouillé.
final class _BrokenStorage extends FlutterSecureStorage {
  const new();

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) => throw Exception('locked');

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) => throw Exception('locked');
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('SecureAccountSpaces', () {
    test('should give the same space to the same account every time', () async {
      final first = await _spaceOf(_lea);

      expect(await _spaceOf(_lea), first);
    });

    test('should give another account a different space and key', () async {
      final lea = await _spaceOf(_lea);
      final sam = await _spaceOf(_sam);

      expect(sam.id, isNot(lea.id));
      expect(sam.key, isNot(lea.key));
    });

    test('should derive the id by HMAC-SHA256 with the device salt', () async {
      FlutterSecureStorage.setMockInitialValues({
        'spaces.salt.v1': base64Url.encode(_salt),
      });
      final mac = await Hmac.sha256().calculateMac(
        utf8.encode(_lea.value),
        secretKey: SecretKey(_salt),
      );
      final expected = mac.bytes
          .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
          .join();

      expect((await _spaceOf(_lea)).id.value, expected);
    });

    test('should never put the account id in the space id', () async {
      final space = await _spaceOf(_lea);

      expect(space.id.value, isNot(contains(_lea.value.toLowerCase())));
    });

    test('should give the same account another id on another device', () async {
      final here = await _spaceOf(_lea);
      FlutterSecureStorage.setMockInitialValues({});

      expect((await _spaceOf(_lea)).id, isNot(here.id));
    });

    test('should keep the key in secure storage under the space id', () async {
      final space = await _spaceOf(_lea);

      final stored = await const FlutterSecureStorage().read(
        key: 'spaces.key.v1.${space.id.value}',
      );

      expect(base64Url.decode(stored!), space.key.bytes);
    });

    test('should refuse a corrupted key rather than replace it', () async {
      final space = await _spaceOf(_lea);
      await const FlutterSecureStorage().write(
        key: 'spaces.key.v1.${space.id.value}',
        value: base64Url.encode([1, 2, 3]),
      );

      final failure = await _failureOf(
        const SecureAccountSpaces(FlutterSecureStorage()),
      );

      expect(failure, SpaceFailure.invalid);
    });

    test('should refuse a corrupted device salt', () async {
      FlutterSecureStorage.setMockInitialValues({'spaces.salt.v1': '%%%'});

      final failure = await _failureOf(
        const SecureAccountSpaces(FlutterSecureStorage()),
      );

      expect(failure, SpaceFailure.invalid);
    });

    test('should report a storage failure when the keychain fails', () async {
      final failure = await _failureOf(
        const SecureAccountSpaces(_BrokenStorage()),
      );

      expect(failure, SpaceFailure.storage);
    });

    test('should forget the key, so the old data can never be read', () async {
      final before = await _spaceOf(_lea);

      final forgotten = await const SecureAccountSpaces(FlutterSecureStorage())
          .forget(before.id);

      expect(forgotten.fold((id) => id, (_) => null), before.id);
      final after = await _spaceOf(_lea);
      expect(after.id, before.id);
      expect(after.key, isNot(before.key));
    });

    test('should remember how long to keep each space', () async {
      const spaces = SecureAccountSpaces(FlutterSecureStorage());
      final lea = (await _spaceOf(_lea)).id;
      final sam = (await _spaceOf(_sam)).id;

      await spaces.keepFor(lea, 5);

      expect(await spaces.keptYears(lea), 5);
      expect(await spaces.keptYears(sam), isNull);
    });

    test('should not keep a forgotten space, until it is gone', () async {
      const spaces = SecureAccountSpaces(FlutterSecureStorage());
      final lea = (await _spaceOf(_lea)).id;
      await spaces.keepFor(lea, 5);

      await spaces.forget(lea);
      expect(await spaces.keptYears(lea), 0);

      await spaces.release(lea);
      expect(await spaces.keptYears(lea), isNull);
    });

    for (final value in ['-1', 'soon']) {
      test('should not trust a duration of $value', () async {
        const spaces = SecureAccountSpaces(FlutterSecureStorage());
        final lea = (await _spaceOf(_lea)).id;
        await const FlutterSecureStorage().write(
          key: 'spaces.kept_years.v1.${lea.value}',
          value: value,
        );

        expect(await spaces.keptYears(lea), isNull);
      });
    }

    test('should not know the duration when the keychain fails', () async {
      final lea = (await _spaceOf(_lea)).id;

      expect(
        await const SecureAccountSpaces(_BrokenStorage()).keptYears(lea),
        isNull,
      );
    });

    test("should keep the other accounts' keys when forgetting one", () async {
      final lea = await _spaceOf(_lea);
      final sam = await _spaceOf(_sam);

      await const SecureAccountSpaces(FlutterSecureStorage()).forget(lea.id);

      expect(await _spaceOf(_sam), sam);
    });

    test('should report a storage failure when it cannot forget', () async {
      final lea = await _spaceOf(_lea);

      final result = await const SecureAccountSpaces(_BrokenStorage())
          .forget(lea.id);

      expect(result.fold((_) => null, (f) => f), SpaceFailure.storage);
    });
  });
}
