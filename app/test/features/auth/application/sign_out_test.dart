import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/application/sign_out.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';

import 'auth_fakes.dart';

void main() {
  late FakeSessionStore store;
  late FakeTokenRevoker revoker;
  late SignOut signOut;

  setUp(() {
    store = FakeSessionStore()
      ..stored = StoredSession(account: testAccount, tokens: testTokens);
    revoker = FakeTokenRevoker();
    signOut = SignOut(store, revoker);
  });

  group('SignOut', () {
    test('should delete the session from the device', () async {
      await signOut();

      expect(store.stored, isNull);
    });

    test(
      'should revoke the refresh token, which ends the whole grant',
      () async {
        await signOut();

        expect(revoker.revoked, [testTokens.refreshToken]);
      },
    );

    test(
      'should revoke the access token when there is no refresh token',
      () async {
        store.stored = StoredSession(
          account: testAccount,
          tokens: testFreshTokens,
        );

        await signOut();

        expect(revoker.revoked, ['ya29.fresh']);
      },
    );

    test('should not wait for the revocation, which may be offline', () async {
      revoker.gate = Completer<void>();

      await signOut();

      expect(store.stored, isNull);
      expect(revoker.revoked, hasLength(1));
    });

    test('should do nothing more without a session', () async {
      store.stored = null;

      await signOut();

      expect(revoker.revoked, isEmpty);
    });
  });
}
