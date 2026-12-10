import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/infrastructure/api_client.dart';
import 'package:ytmusic_client/core/infrastructure/bearer_interceptor.dart';
import 'package:ytmusic_client/features/auth/application/session_keeper.dart';
import 'package:ytmusic_client/features/auth/domain/device_sign_in_repository.dart';
import 'package:ytmusic_client/features/auth/domain/session_probe.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';
import 'package:ytmusic_client/features/auth/domain/token_refresher.dart';
import 'package:ytmusic_client/features/auth/domain/token_revoker.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_device_sign_in_repository.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_session_probe.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_token_refresher.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_token_revoker.dart';
import 'package:ytmusic_client/features/auth/infrastructure/secure_session_store.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';

// Assemblage de la feature auth : seul endroit où la présentation connaît les
// implémentations ; les tests remplacent ces providers par des doubles.

/// Heure courante.
final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// Attente entre deux vérifications de la connexion par code.
final delayProvider = Provider<Delay>((ref) => Future<void>.delayed);

/// Stockage sécurisé de la session.
final sessionStoreProvider = Provider<SessionStore>(
  (ref) => const SecureSessionStore(FlutterSecureStorage()),
);

/// Connexion par code, relayée par le serveur.
final deviceSignInRepositoryProvider = Provider<DeviceSignInRepository>(
  (ref) => HttpDeviceSignInRepository(
    ref.watch(apiClientProvider),
    ref.watch(clockProvider),
  ),
);

/// Rafraîchissement du jeton d'accès, sur le client HTTP sans jeton.
final tokenRefresherProvider = Provider<TokenRefresher>(
  (ref) => HttpTokenRefresher(
    ref.watch(apiClientProvider),
    ref.watch(clockProvider),
  ),
);

/// Révocation à la déconnexion, sur le client HTTP sans jeton.
final tokenRevokerProvider = Provider<TokenRevoker>(
  (ref) => HttpTokenRevoker(ref.watch(apiClientProvider)),
);

/// Session ouverte : jeton d'accès des requêtes, rafraîchi au besoin. Un
/// rafraîchissement refusé expire la session (US-AUTH-06).
final sessionKeeperProvider = Provider<SessionKeeper>(
  (ref) => SessionKeeper(
    store: ref.watch(sessionStoreProvider),
    refresher: ref.watch(tokenRefresherProvider),
    clock: ref.watch(clockProvider),
    onExpired: (account) =>
        ref.read(authStateProvider.notifier).sessionExpired(account),
  ),
);

/// Client HTTP des routes protégées du serveur : porte le jeton d'accès.
final authenticatedApiClientProvider = Provider<Dio>((ref) {
  final dio = Dio(apiBaseOptions());
  dio.interceptors.add(
    BearerInterceptor(ref.watch(sessionKeeperProvider), retry: dio.fetch),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// Vérification en ligne de la session restaurée.
final sessionProbeProvider = Provider<SessionProbe>(
  (ref) => HttpSessionProbe(ref.watch(authenticatedApiClientProvider)),
);

/// Ouvre une page dans le navigateur du système, jamais dans une WebView
/// (Google l'interdit ; securite.md, A07).
typedef UrlOpener = Future<bool> Function(Uri uri);

/// Ouverture des pages externes.
final urlOpenerProvider = Provider<UrlOpener>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);
