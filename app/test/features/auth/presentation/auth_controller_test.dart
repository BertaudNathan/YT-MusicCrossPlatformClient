import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

ProviderContainer _container() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('AuthController', () {
    test('should start unauthenticated until session restore exists', () {
      expect(_container().read(authStateProvider), const Unauthenticated());
    });

    test('should become authenticated when an account signs in', () {
      final container = _container();

      container.read(authStateProvider.notifier).signedIn(_account);

      expect(container.read(authStateProvider), Authenticated(_account));
    });

    test('should become unauthenticated when the account signs out', () {
      final container = _container();
      container.read(authStateProvider.notifier).signedIn(_account);

      container.read(authStateProvider.notifier).signedOut();

      expect(container.read(authStateProvider), const Unauthenticated());
    });
  });
}
