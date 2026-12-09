import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';

/// Garde centrale de navigation (docs/conventions/auth.md) : renvoie la route
/// où aller, ou `null` pour rester sur [location].
///
/// Sans compte connecté, tout contenu mène à la connexion ; la route demandée
/// est mémorisée et rouverte après connexion, si elle est interne (OWASP A10).
///
/// Les pages légales restent ouvertes à tous (US-PRIVACY-06).
String? authRedirect(AuthState state, Uri location) {
  if (AppRoutes.isPublic(location.path)) return null;
  return switch (state) {
    Authenticated() => _leaveGate(location),
    Unknown() => _enterGate(AppRoutes.starting, location),
    Unauthenticated() || SessionExpired() =>
      AppRoutes.isSignInGate(location.path)
          ? null
          : _enterGate(AppRoutes.welcome, location),
  };
}

/// Route de la connexion par code, depuis l'accueil [welcome] : la route
/// demandée avant connexion suit, si elle est sûre.
String signInLocation(Uri welcome) {
  final from = _requestedRoute(welcome);
  final query = from == null ? null : {AppRoutes.fromParameter: from};
  return Uri(path: AppRoutes.signIn, queryParameters: query).toString();
}

String? _enterGate(String gate, Uri location) {
  if (location.path == gate) return null;
  final from = AppRoutes.isGate(location.path)
      ? _requestedRoute(location)
      : location.toString();
  final query = from == null ? null : {AppRoutes.fromParameter: from};
  return Uri(path: gate, queryParameters: query).toString();
}

String? _leaveGate(Uri location) {
  if (!AppRoutes.isGate(location.path)) return null;
  return _requestedRoute(location) ?? AppRoutes.home;
}

/// Route mémorisée, seulement si c'est un chemin interne vers du contenu :
/// jamais une autre origine, ni un écran de connexion (boucle).
String? _requestedRoute(Uri location) {
  final raw = location.queryParameters[AppRoutes.fromParameter];
  if (raw == null || !raw.startsWith('/') || raw.startsWith('//')) {
    return null;
  }
  final route = Uri.tryParse(raw);
  final isInternal = route != null && !route.hasScheme && !route.hasAuthority;
  return isInternal && !AppRoutes.isGate(route.path) ? raw : null;
}
