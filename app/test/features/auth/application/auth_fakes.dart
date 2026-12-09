import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/device_authorization.dart';
import 'package:ytmusic_client/features/auth/domain/device_sign_in_repository.dart';
import 'package:ytmusic_client/features/auth/domain/poll_result.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';

/// Données et doubles de test partagés par les tests de la feature auth.
final testNow = DateTime.utc(2026, 12, 8, 10);

final testAccount = Account(
  id: AccountId.create('UC123').fold((v) => v, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((v) => v, (f) => throw StateError(f.code)),
);

final DeviceAuthorization testAuthorization = DeviceAuthorization.create(
  deviceCode: 'AH-device',
  userCode: 'ABCD-EFGH',
  verificationUrl: 'https://www.google.com/device',
  expiresInSeconds: 60,
  intervalSeconds: 5,
  now: testNow,
).fold((v) => v, (f) => throw StateError(f.code));

final SessionTokens testTokens = SessionTokens.create(
  accessToken: 'ya29.access',
  refreshToken: '1//refresh',
  expiresInSeconds: 3600,
  now: testNow,
).fold((v) => v, (f) => throw StateError(f.code));

/// Horloge qui avance à chaque attente simulée.
final class FakeClock implements Clock {
  DateTime current = testNow;

  @override
  DateTime now() => current;

  /// Attente simulée : avance l'horloge sans attendre réellement.
  Future<void> delay(Duration duration) async {
    waits.add(duration);
    current = current.add(duration);
  }

  final waits = <Duration>[];
}

final class FakeDeviceSignInRepository implements DeviceSignInRepository {
  Result<DeviceAuthorization, SignInFailure> code = Success(testAuthorization);
  final pollResults = <Result<PollResult, SignInFailure>>[];
  Result<Account, SignInFailure> account = Success(testAccount);
  final polled = <String>[];
  final fetchedWith = <SessionTokens>[];

  @override
  Future<Result<DeviceAuthorization, SignInFailure>> requestCode() async =>
      code;

  @override
  Future<Result<PollResult, SignInFailure>> poll(
    DeviceAuthorization authorization,
  ) async {
    polled.add(authorization.deviceCode);
    return pollResults.isEmpty
        ? const Success(PollPending())
        : pollResults.removeAt(0);
  }

  @override
  Future<Result<Account, SignInFailure>> fetchAccount(
    SessionTokens tokens,
  ) async {
    fetchedWith.add(tokens);
    return account;
  }
}

final class FakeSessionStore implements SessionStore {
  StoredSession? stored;
  bool failOnSave = false;

  @override
  Future<StoredSession?> read() async => stored;

  @override
  Future<Result<void, SignInFailure>> save(StoredSession session) async {
    if (failOnSave) return const Err(SignInFailure.storage);
    stored = session;
    return const Success(null);
  }

  @override
  Future<void> clear() async => stored = null;
}
