import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';

import '../application/auth_fakes.dart';

ProviderContainer _container(FakeSessionStore store) {
  final container = ProviderContainer(
    overrides: [sessionStoreProvider.overrideWithValue(store)],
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

      container.read(authStateProvider.notifier).signedOut();

      expect(container.read(authStateProvider), const Unauthenticated());
    });
  });
}
