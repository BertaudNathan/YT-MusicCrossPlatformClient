import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/application/session_keeper.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/session_failure.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';

import 'auth_fakes.dart';

final class _Keeper {
  final store = FakeSessionStore()
    ..stored = StoredSession(account: testAccount, tokens: testTokens);
  final refresher = FakeTokenRefresher();
  final clock = FakeClock();
  final expired = <Account>[];

  late final keeper = SessionKeeper(
    store: store,
    refresher: refresher,
    clock: clock,
    onExpired: expired.add,
  );

  /// Place l'horloge après l'expiration du jeton d'accès enregistré.
  void expireAccessToken() =>
      clock.current = testNow.add(const Duration(hours: 2));
}

String? _token(Result<String, SessionFailure> result) =>
    result.fold((token) => token, (_) => null);

SessionFailure? _failure(Result<String, SessionFailure> result) =>
    result.fold((_) => null, (failure) => failure);

void main() {
  group('accessToken', () {
    test('should give the stored token while it is valid', () async {
      final keeper = _Keeper();

      expect(_token(await keeper.keeper.accessToken()), 'ya29.access');
      expect(keeper.refresher.refreshedWith, isEmpty);
    });

    test('should renew an expiring token and keep the new one', () async {
      final keeper = _Keeper()..expireAccessToken();

      final token = await keeper.keeper.accessToken();

      expect(_token(token), 'ya29.fresh');
      expect(keeper.refresher.refreshedWith, ['1//refresh']);
      expect(keeper.store.stored?.tokens.accessToken, 'ya29.fresh');
      expect(keeper.store.stored?.tokens.refreshToken, '1//refresh');
    });

    test('should renew only once for simultaneous requests', () async {
      final keeper = _Keeper()..expireAccessToken();
      keeper.refresher.gate = Completer<void>();

      final requests = [
        keeper.keeper.accessToken(),
        keeper.keeper.accessToken(),
      ];
      keeper.refresher.gate!.complete();

      expect((await Future.wait(requests)).map(_token), [
        'ya29.fresh',
        'ya29.fresh',
      ]);
      expect(keeper.refresher.refreshedWith, hasLength(1));
    });

    test('should expire the session when Google refuses', () async {
      final keeper = _Keeper()..expireAccessToken();
      keeper.refresher.result = const Err(SessionFailure.expired);

      final token = await keeper.keeper.accessToken();

      expect(_failure(token), SessionFailure.expired);
      expect(keeper.expired, [testAccount]);
    });

    test('should expire the session without a refresh token', () async {
      final keeper = _Keeper()..expireAccessToken();
      keeper.store.stored = StoredSession(
        account: testAccount,
        tokens: SessionTokens.restore(
          accessToken: 'ya29.access',
          refreshToken: null,
          expiresAt: testNow,
        ).fold((tokens) => tokens, (f) => throw StateError(f.code)),
      );

      expect(
        _failure(await keeper.keeper.accessToken()),
        SessionFailure.expired,
      );
      expect(keeper.refresher.refreshedWith, isEmpty);
      expect(keeper.expired, [testAccount]);
    });

    test('should keep the session open when offline', () async {
      final keeper = _Keeper()..expireAccessToken();
      keeper.refresher.result = const Err(SessionFailure.network);

      final token = await keeper.keeper.accessToken();

      expect(_failure(token), SessionFailure.network);
      expect(keeper.expired, isEmpty);
      expect(keeper.store.stored?.tokens, testTokens);
    });

    test('should still give the new token when it cannot be saved', () async {
      final keeper = _Keeper()..expireAccessToken();
      keeper.store.failOnSave = true;

      expect(_token(await keeper.keeper.accessToken()), 'ya29.fresh');
    });

    test('should refuse without a stored session', () async {
      final keeper = _Keeper();
      keeper.store.stored = null;

      expect(
        _failure(await keeper.keeper.accessToken()),
        SessionFailure.expired,
      );
      expect(keeper.expired, isEmpty);
    });

    test('should drop a renewal finished after a sign-out', () async {
      final keeper = _Keeper()..expireAccessToken();
      keeper.refresher.gate = Completer<void>();
      final pending = keeper.keeper.accessToken();
      await pumpEventQueue();

      keeper.store.stored = null;
      keeper.keeper.forget();
      keeper.refresher.gate!.complete();

      expect(_failure(await pending), SessionFailure.expired);
      expect(keeper.store.stored, isNull);
      expect(keeper.expired, isEmpty);
    });

    test(
      'should keep the new account after a renewal of the old one',
      () async {
        final keeper = _Keeper()..expireAccessToken();
        keeper.refresher.gate = Completer<void>();
        final pending = keeper.keeper.accessToken();
        await pumpEventQueue();
        final newSession = StoredSession(
          account: otherAccount,
          tokens: SessionTokens.create(
            accessToken: 'ya29.other',
            refreshToken: '1//other',
            expiresInSeconds: 3600,
            now: keeper.clock.current,
          ).fold((tokens) => tokens, (f) => throw StateError(f.code)),
        );

        keeper.store.stored = newSession;
        keeper.keeper.forget();
        keeper.refresher.gate!.complete();
        await pending;

        expect(keeper.store.stored, newSession);
        expect(_token(await keeper.keeper.accessToken()), 'ya29.other');
        expect(keeper.refresher.refreshedWith, hasLength(1));
      },
    );

    test('should read the session again once forgotten', () async {
      final keeper = _Keeper();
      await keeper.keeper.accessToken();
      keeper.store.stored = null;

      keeper.keeper.forget();

      expect(
        _failure(await keeper.keeper.accessToken()),
        SessionFailure.expired,
      );
    });
  });

  group('renewAfterRejection', () {
    test('should renew the token the server refused', () async {
      final keeper = _Keeper();

      final token = await keeper.keeper.renewAfterRejection('ya29.access');

      expect(_token(token), 'ya29.fresh');
      expect(keeper.refresher.refreshedWith, ['1//refresh']);
    });

    test('should reuse a token renewed in the meantime', () async {
      final keeper = _Keeper();

      final token = await keeper.keeper.renewAfterRejection('ya29.older');

      expect(_token(token), 'ya29.access');
      expect(keeper.refresher.refreshedWith, isEmpty);
    });

    test('should refuse without a stored session', () async {
      final keeper = _Keeper();
      keeper.store.stored = null;

      final token = await keeper.keeper.renewAfterRejection('ya29.access');

      expect(_failure(token), SessionFailure.expired);
    });
  });
}
