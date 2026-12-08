import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_device_sign_in_repository.dart';
import 'package:ytmusic_client/features/auth/infrastructure/secure_session_store.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  test('should assemble the real implementations', () {
    expect(container.read(clockProvider), isA<SystemClock>());
    expect(container.read(sessionStoreProvider), isA<SecureSessionStore>());
    expect(
      container.read(deviceSignInRepositoryProvider),
      isA<HttpDeviceSignInRepository>(),
    );
    expect(container.read(urlOpenerProvider), isA<UrlOpener>());
  });

  test('should wait for the requested duration', () async {
    await expectLater(container.read(delayProvider)(Duration.zero), completes);
  });
}
