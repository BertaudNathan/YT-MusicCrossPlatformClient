import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ytmusic_client/features/auth/presentation/welcome_page.dart';

/// Chemins des routes, centralisés.
abstract final class AppRoutes {
  static const welcome = '/';
}

/// Routeur de l'app. La garde d'authentification (`redirect`) sera ajoutée
/// avec la feature auth (docs/conventions/auth.md).
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.welcome,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        // Le flux de connexion n'existe pas encore : il sera branché ici.
        builder: (context, state) => WelcomePage(onSignIn: () {}),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
