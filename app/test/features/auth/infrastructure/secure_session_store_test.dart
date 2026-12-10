import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';
import 'package:ytmusic_client/features/auth/infrastructure/secure_session_store.dart';

import '../application/auth_fakes.dart';

/// Stockage qui échoue, comme une plateforme sans trousseau disponible.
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
  }) => throw PlatformException(code: 'unavailable');

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) => throw PlatformException(code: 'unavailable');

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) => throw PlatformException(code: 'unavailable');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final session = StoredSession(account: testAccount, tokens: testTokens);

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('should read back the saved session', () async {
    const store = SecureSessionStore(FlutterSecureStorage());

    await store.save(session);

    expect(await store.read(), session);
  });

  test('should read nothing when no session was saved', () async {
    expect(
      await const SecureSessionStore(FlutterSecureStorage()).read(),
      isNull,
    );
  });

  test('should forget the session once cleared', () async {
    const store = SecureSessionStore(FlutterSecureStorage());
    await store.save(session);

    await store.clear();

    expect(await store.read(), isNull);
  });

  for (final (label, raw) in [
    ('not JSON', 'not json'),
    ('incomplete', '{"channelId": "UC123"}'),
    (
      'invalid',
      '{"channelId": "U C", "name": "Léa", "accessToken": "a", '
          '"refreshToken": null, "expiresAt": "2026-12-08T10:00:00.000Z"}',
    ),
    (
      'with invalid tokens',
      '{"channelId": "UC123", "name": "Léa", "accessToken": "", '
          '"refreshToken": null, "expiresAt": "2026-12-08T10:00:00.000Z"}',
    ),
    (
      'with an invalid date',
      '{"channelId": "UC123", "name": "Léa", "accessToken": "a", '
          '"refreshToken": null, "expiresAt": "tomorrow"}',
    ),
  ]) {
    test('should ignore a stored session that is $label', () async {
      FlutterSecureStorage.setMockInitialValues({'auth.session.v1': raw});

      expect(
        await const SecureSessionStore(FlutterSecureStorage()).read(),
        isNull,
      );
    });
  }

  test('should report a storage failure when saving fails', () async {
    final result = await const SecureSessionStore(_BrokenStorage())
        .save(session);

    expect(result, isA<Err<void, SignInFailure>>());
  });

  test('should not throw when clearing fails', () async {
    await expectLater(
      const SecureSessionStore(_BrokenStorage()).clear(),
      completes,
    );
  });

  test('should read nothing when the platform storage fails', () async {
    expect(await const SecureSessionStore(_BrokenStorage()).read(), isNull);
  });
}
