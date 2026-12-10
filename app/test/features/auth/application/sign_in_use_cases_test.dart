import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/application/complete_sign_in.dart';
import 'package:ytmusic_client/features/auth/application/restore_session.dart';
import 'package:ytmusic_client/features/auth/application/start_device_sign_in.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';

import 'auth_fakes.dart';

void main() {
  late FakeDeviceSignInRepository repository;
  late FakeSessionStore store;

  setUp(() {
    repository = FakeDeviceSignInRepository();
    store = FakeSessionStore();
  });

  group('StartDeviceSignIn', () {
    test('should return the code to display', () async {
      final outcome = await StartDeviceSignIn(repository)();

      expect(outcome.fold((a) => a.userCode, (_) => null), 'ABCD-EFGH');
    });
  });

  group('CompleteSignIn', () {
    test('should identify the account and keep the session', () async {
      final outcome = await CompleteSignIn(repository, store)(testTokens);

      expect(outcome.fold((a) => a, (_) => null), testAccount);
      expect(repository.fetchedWith, [testTokens]);
      expect(
        store.stored,
        StoredSession(account: testAccount, tokens: testTokens),
      );
    });

    test('should keep nothing when the account cannot be identified', () async {
      repository.account = const Err(SignInFailure.noChannel);

      final outcome = await CompleteSignIn(repository, store)(testTokens);

      expect(outcome.fold((_) => null, (f) => f), SignInFailure.noChannel);
      expect(store.stored, isNull);
    });

    test('should fail when the session cannot be stored', () async {
      store.failOnSave = true;

      final outcome = await CompleteSignIn(repository, store)(testTokens);

      expect(outcome.fold((_) => null, (f) => f), SignInFailure.storage);
    });
  });

  group('RestoreSession', () {
    test('should sign in the stored account, even offline', () async {
      store.stored = StoredSession(account: testAccount, tokens: testTokens);

      expect(await RestoreSession(store)(), Authenticated(testAccount));
    });

    test('should stay signed out when nothing is stored', () async {
      expect(await RestoreSession(store)(), const Unauthenticated());
    });
  });

  group('StoredSession', () {
    test('should hide personal data in toString', () {
      final session = StoredSession(account: testAccount, tokens: testTokens);

      expect(session.toString(), isNot(contains('ya29')));
      expect(session.toString(), isNot(contains('UC123')));
      expect(
        session.hashCode,
        StoredSession(account: testAccount, tokens: testTokens).hashCode,
      );
    });
  });
}
