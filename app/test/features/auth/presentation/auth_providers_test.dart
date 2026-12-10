import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/infrastructure/bearer_interceptor.dart';
import 'package:ytmusic_client/features/auth/application/session_keeper.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_device_sign_in_repository.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_session_probe.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_token_refresher.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_token_revoker.dart';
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
    expect(container.read(tokenRefresherProvider), isA<HttpTokenRefresher>());
    expect(container.read(tokenRevokerProvider), isA<HttpTokenRevoker>());
    expect(container.read(sessionKeeperProvider), isA<SessionKeeper>());
    expect(container.read(sessionProbeProvider), isA<HttpSessionProbe>());
  });

  test('should wait for the requested duration', () async {
    await expectLater(container.read(delayProvider)(Duration.zero), completes);
  });

  test('should send the access token on protected requests', () {
    final dio = container.read(authenticatedApiClientProvider);

    expect(dio.interceptors.whereType<BearerInterceptor>(), hasLength(1));
  });
}
