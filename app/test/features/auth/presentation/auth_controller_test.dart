import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/domain/session_failure.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/infrastructure/space_database_opener.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';

import '../application/auth_fakes.dart';
import '../application/space_fakes.dart';

/// Base en mémoire qui note sa fermeture dans le journal partagé.
final class _JournaledDatabase extends SpaceDatabase {
  new(this._journal) : super(NativeDatabase.memory());

  final List<String> _journal;

  @override
  Future<void> close() {
    _journal.add('close');
    return super.close();
  }
}

final class _Opener implements SpaceDatabaseOpener {
  new(this._journal);

  final List<String> _journal;

  @override
  Future<Result<SpaceDatabase, SpaceFailure>> open(AccountSpace space) async =>
      Success(_JournaledDatabase(_journal));
}

/// Espaces partagés par un test : journal commun, fichiers et clés factices.
final class _Spaces {
  final journal = <String>[];
  late final keys = FakeAccountSpaces(journal);
  late final files = FakeSpaceFiles(journal);
}

ProviderContainer _container(
  FakeSessionStore store, {
  FakeSessionProbe? probe,
  FakeTokenRefresher? refresher,
  FakeTokenRevoker? revoker,
  _Spaces? spaces,
}) {
  final local = spaces ?? _Spaces();
  final container = ProviderContainer(
    overrides: [
      sessionStoreProvider.overrideWithValue(store),
      clockProvider.overrideWithValue(FakeClock()),
      sessionProbeProvider.overrideWithValue(probe ?? FakeSessionProbe()),
      tokenRefresherProvider.overrideWithValue(
        refresher ?? FakeTokenRefresher(),
      ),
      tokenRevokerProvider.overrideWithValue(revoker ?? FakeTokenRevoker()),
      accountSpacesProvider.overrideWithValue(local.keys),
      spaceFilesProvider.overrideWithValue(local.files),
      spaceDatabaseOpenerProvider.overrideWithValue(_Opener(local.journal)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('AuthController', () {
    test('should start unknown while the session is being restored', () {
      expect(
        _container(FakeSessionStore()).read(authStateProvider),
        const Unknown(),
      );
    });

    test('should restore the stored account at launch', () async {
      final store = FakeSessionStore()
        ..stored = StoredSession(account: testAccount, tokens: testTokens);
      final container = _container(store)..read(authStateProvider);

      await pumpEventQueue();

      expect(container.read(authStateProvider), Authenticated(testAccount));
    });

    test('should be unauthenticated when no session is stored', () async {
      final container = _container(FakeSessionStore())..read(authStateProvider);

      await pumpEventQueue();

      expect(container.read(authStateProvider), const Unauthenticated());
    });

    test('should become authenticated when an account signs in', () async {
      final container = _container(FakeSessionStore())..read(authStateProvider);
      await pumpEventQueue();

      container.read(authStateProvider.notifier).signedIn(testAccount);

      expect(container.read(authStateProvider), Authenticated(testAccount));
    });

    test('should become unauthenticated when the account signs out', () async {
      final container = _container(FakeSessionStore())..read(authStateProvider);
      await pumpEventQueue();
      container.read(authStateProvider.notifier).signedIn(testAccount);

      await container.read(authStateProvider.notifier).signOut();

      expect(container.read(authStateProvider), const Unauthenticated());
    });
  });
  group('AuthController with a stored session', () {
    StoredSession session() =>
        StoredSession(account: testAccount, tokens: testTokens);

    test('should confirm the restored session online', () async {
      final probe = FakeSessionProbe();
      _container(
        FakeSessionStore()..stored = session(),
        probe: probe,
      ).read(authStateProvider);

      await pumpEventQueue();

      expect(probe.confirmations, 1);
    });

    test('should not confirm anything without a session', () async {
      final probe = FakeSessionProbe();
      _container(FakeSessionStore(), probe: probe).read(authStateProvider);

      await pumpEventQueue();

      expect(probe.confirmations, 0);
    });

    test('should expire when Google refuses to renew the token', () async {
      final refresher = FakeTokenRefresher()
        ..result = const Err(SessionFailure.expired);
      final container = _container(
        FakeSessionStore()..stored = session(),
        refresher: refresher,
      )..read(authStateProvider);
      await pumpEventQueue();

      await container
          .read(sessionKeeperProvider)
          .renewAfterRejection('ya29.access');

      expect(container.read(authStateProvider), SessionExpired(testAccount));
    });

    test('should ignore an expiry for another account', () async {
      final container = _container(FakeSessionStore())..read(authStateProvider);
      await pumpEventQueue();
      container.read(authStateProvider.notifier).signedIn(testAccount);

      container.read(authStateProvider.notifier).sessionExpired(otherAccount);

      expect(container.read(authStateProvider), Authenticated(testAccount));
    });

    test('should ignore an expiry when signed out', () async {
      final container = _container(FakeSessionStore())..read(authStateProvider);
      await pumpEventQueue();

      container.read(authStateProvider.notifier).sessionExpired(testAccount);

      expect(container.read(authStateProvider), const Unauthenticated());
    });

    test('should use the new session after signing in again', () async {
      final store = FakeSessionStore()..stored = session();
      final container = _container(store)..read(authStateProvider);
      await pumpEventQueue();
      await container.read(sessionKeeperProvider).accessToken();
      store.stored = StoredSession(
        account: testAccount,
        tokens: testFreshTokens,
      );

      container.read(authStateProvider.notifier).signedIn(testAccount);

      final token = await container.read(sessionKeeperProvider).accessToken();
      expect(token.fold((t) => t, (_) => null), 'ya29.fresh');
    });
  });
  group('AuthController.signOut', () {
    test('should forget the session and revoke it', () async {
      final store = FakeSessionStore()
        ..stored = StoredSession(account: testAccount, tokens: testTokens);
      final revoker = FakeTokenRevoker();
      final container = _container(store, revoker: revoker)
        ..read(authStateProvider);
      await pumpEventQueue();

      await container.read(authStateProvider.notifier).signOut();

      expect(container.read(authStateProvider), const Unauthenticated());
      expect(store.stored, isNull);
      expect(revoker.revoked, [testTokens.refreshToken]);
      final token = await container.read(sessionKeeperProvider).accessToken();
      expect(token.fold((t) => t, (f) => f), SessionFailure.expired);
    });

    test('should keep the local data by default', () async {
      final spaces = _Spaces();
      final container = await _signedIn(spaces);

      await container.read(authStateProvider.notifier).signOut();

      expect(spaces.keys.forgotten, isEmpty);
      expect(spaces.journal, isNot(contains('delete')));
    });

    test('should erase the local data when asked, once locked', () async {
      final spaces = _Spaces();
      final container = await _signedIn(spaces);
      final lea = fakeSpaceOf(testAccount.id).id;
      spaces.files.sizes[lea] = 4096;

      await container
          .read(authStateProvider.notifier)
          .signOut(eraseLocalData: true);

      expect(container.read(authStateProvider), const Unauthenticated());
      // La fermeture à la déconnexion suit ; la base l'accepte deux fois.
      expect(spaces.journal.take(3), ['close', 'forget', 'delete']);
      expect(spaces.files.sizes, isEmpty);
    });

    test('should tell how much room the local data takes', () async {
      final spaces = _Spaces();
      final container = await _signedIn(spaces);
      spaces.files.sizes[fakeSpaceOf(testAccount.id).id] = 12345;

      final size = await container
          .read(authStateProvider.notifier)
          .localDataSize();

      expect(size, 12345);
    });

    test('should give no size without a signed-in account', () async {
      final container = _container(FakeSessionStore())..read(authStateProvider);
      await pumpEventQueue();

      final size = await container
          .read(authStateProvider.notifier)
          .localDataSize();

      expect(size, isNull);
    });
  });
}

Future<ProviderContainer> _signedIn(_Spaces spaces) async {
  final store = FakeSessionStore()
    ..stored = StoredSession(account: testAccount, tokens: testTokens);
  final container = _container(store, spaces: spaces)
    ..read(authStateProvider)
    ..listen(openSpaceProvider, (_, _) {});
  await pumpEventQueue();
  await container.read(openSpaceProvider.future);
  return container;
}
