import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ytmusic_client/core/routing/account_navigation.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/routing/auth_redirect.dart';
import 'package:ytmusic_client/core/routing/catalog_links.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/sign_in_page.dart';
import 'package:ytmusic_client/features/auth/presentation/starting_page.dart';
import 'package:ytmusic_client/features/auth/presentation/welcome_page.dart';
import 'package:ytmusic_client/features/downloads/presentation/downloads_page.dart';
import 'package:ytmusic_client/features/home/presentation/home_page.dart';
import 'package:ytmusic_client/features/legal/presentation/legal_document.dart';
import 'package:ytmusic_client/features/legal/presentation/legal_links.dart';
import 'package:ytmusic_client/features/legal/presentation/legal_page.dart';
import 'package:ytmusic_client/features/library/presentation/library_page.dart';
import 'package:ytmusic_client/features/library/presentation/liked_page.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_page.dart';
import 'package:ytmusic_client/features/offline/presentation/pending_changes_page.dart';
import 'package:ytmusic_client/features/player/presentation/full_player_page.dart';
import 'package:ytmusic_client/features/player/presentation/player_shell.dart';
import 'package:ytmusic_client/features/player/presentation/queue_page.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_routes.dart';
import 'package:ytmusic_client/features/search/presentation/search_page.dart';
import 'package:ytmusic_client/features/settings/presentation/settings_page.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_history_page.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_notice.dart';
import 'package:ytmusic_client/features/stats/presentation/retrospective_page.dart';
import 'package:ytmusic_client/features/stats/presentation/stats_page.dart';

/// Routeur de l'app. Toutes les routes passent par la garde centrale
/// [authRedirect] (docs/conventions/auth.md) : aucune vérification dans les
/// pages.
final appRouterProvider = Provider<GoRouter>((ref) {
  // Le routeur n'est pas recréé à chaque changement d'état : il réévalue la
  // garde quand cet écouteur change.
  final authState = ValueNotifier<AuthState>(ref.read(authStateProvider));
  ref.listen(authStateProvider, (_, next) => authState.value = next);
  final auth = ref.read(authStateProvider.notifier);
  late final GoRouter router;
  router = GoRouter(
    initialLocation: AppRoutes.welcome,
    refreshListenable: authState,
    redirect: (context, state) => authRedirect(authState.value, state.uri),
    routes: _routes(authState, (
      signOut: auth.signOut,
      // Les données restent ; le nouveau code laisse Google redemander le
      // compte ou la chaîne (US-AUTH-04).
      switchAccount: () async {
        await auth.signOut();
        router.go(AppRoutes.signIn);
      },
      localDataSize: auth.localDataSize,
    )),
  );
  ref.onDispose(() {
    router.dispose();
    authState.dispose();
  });
  return router;
});

/// Actions du compte connecté, offertes par l'accueil.
typedef _AccountActions = ({
  SignOutCallback signOut,
  Future<void> Function() switchAccount,
  Future<int?> Function() localDataSize,
});

List<RouteBase> _routes(
  ValueListenable<AuthState> authState,
  _AccountActions actions,
) => [
  _welcomeRoute(authState),
  GoRoute(
    path: AppRoutes.signIn,
    builder: (context, state) => const SignInPage(),
  ),
  GoRoute(
    path: AppRoutes.starting,
    builder: (context, state) => const StartingPage(),
  ),
  _accountShell(authState, actions),
  // Hors de la coquille : le plein écran remplace le mini-lecteur.
  GoRoute(
    path: AppRoutes.player,
    builder: (context, state) => const FullPlayerPage(),
  ),
  for (final document in LegalDocument.values) _legalRoute(document),
];

/// Pages du compte connecté : le mini-lecteur reste sous elles, et la barre
/// latérale à côté sur un écran large.
ShellRoute _accountShell(
  ValueListenable<AuthState> authState,
  _AccountActions actions,
) {
  final pages = GlobalKey<NavigatorState>();
  return ShellRoute(
    navigatorKey: pages,
    builder: (context, state, child) =>
        _playerShell(context, state, pages, child),
    routes: [
      _homeRoute(authState, actions),
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => const SearchPage(),
      ),
      GoRoute(
        path: AppRoutes.library,
        builder: (context, state) => const LibraryPage(),
      ),
      playlistRoute,
      likedRoute,
      ..._offlineRoutes,
      GoRoute(
        path: AppRoutes.queue,
        builder: (context, state) => const QueuePage(),
      ),
      _settingsRoute,
      _listeningHistoryRoute,
      _statsRoute,
      _retrospectiveRoute,
      ...catalogPageRoutes,
    ],
  );
}

final GoRoute _settingsRoute = GoRoute(
  path: AppRoutes.settings,
  builder: (context, state) => SettingsPage(
    onOpenStats: () => context.push(AppRoutes.stats),
    onOpenHistory: () => context.push(AppRoutes.listeningHistory),
  ),
);

final GoRoute _listeningHistoryRoute = GoRoute(
  path: AppRoutes.listeningHistory,
  builder: (context, state) => const ListeningHistoryPage(),
);

/// Statistiques, ouvertes depuis les paramètres : y aller, c'est y revenir,
/// sauf après un lien direct.
final GoRoute _statsRoute = GoRoute(
  path: AppRoutes.stats,
  builder: (context, state) => StatsPage(
    onOpenArtist: (id) => openArtistPage(context, id),
    onOpenRetrospective: (year) =>
        context.push(AppRoutes.retrospectiveOf(year)),
    onOpenSettings: () =>
        context.canPop() ? context.pop() : context.go(AppRoutes.settings),
  ),
);

/// Rétrospective d'une année (US-STATS-04). Un chemin peut venir d'un lien :
/// une année mal écrite mène aux statistiques.
final GoRoute _retrospectiveRoute = GoRoute(
  path: AppRoutes.retrospective,
  redirect: (context, state) => _yearOf(state) == null ? AppRoutes.stats : null,
  builder: (context, state) => switch (_yearOf(state)) {
    final year? => RetrospectivePage(
      year: year,
      onOpenStats: () =>
          context.canPop() ? context.pop() : context.go(AppRoutes.stats),
    ),
    null => const SizedBox.shrink(),
  },
);

final _fourDigits = RegExp(r'^[0-9]{4}$');

int? _yearOf(GoRouterState state) {
  final raw = state.pathParameters['year'] ?? '';
  return _fourDigits.hasMatch(raw) ? int.parse(raw) : null;
}

/// Ce qui attend le réseau : modifications à envoyer, téléchargements.
final List<GoRoute> _offlineRoutes = [
  GoRoute(
    path: AppRoutes.pendingChanges,
    builder: (context, state) => const PendingChangesPage(),
  ),
  GoRoute(
    path: AppRoutes.downloads,
    builder: (context, state) => const DownloadsPage(),
  ),
];

GoRoute _homeRoute(
  ValueListenable<AuthState> authState,
  _AccountActions actions,
) => GoRoute(
  path: AppRoutes.home,
  builder: (context, state) => HomePage(
    accountName: switch (authState.value) {
      Authenticated(:final account) => account.name.value,
      _ => '',
    },
    onSignOut: actions.signOut,
    onSwitchAccount: actions.switchAccount,
    localDataSize: actions.localDataSize,
    onSearch: () => context.push(AppRoutes.search),
    onOpenLibrary: () => context.push(AppRoutes.library),
    onOpenSettings: () => context.push(AppRoutes.settings),
  ),
);

Widget _playerShell(
  BuildContext context,
  GoRouterState state,
  GlobalKey<NavigatorState> pages,
  Widget child,
) => ListeningNoticeGate(
  onOpenPolicy: () => context.push(AppRoutes.privacyPolicy),
  child: PlayerShell(
    navigation: AccountNavigation(path: state.uri.path, pages: pages),
    // Sur la file elle-même, le mini-lecteur ne la propose pas.
    onOpenQueue: state.uri.path == AppRoutes.queue
        ? null
        : () => context.push(AppRoutes.queue),
    onOpenPlayer: () => context.push(AppRoutes.player),
    child: child,
  ),
);

GoRoute _welcomeRoute(ValueListenable<AuthState> authState) => GoRoute(
  path: AppRoutes.welcome,
  builder: (context, state) => WelcomePage(
    onSignIn: () => context.go(signInLocation(state.uri)),
    expiredAccountName: switch (authState.value) {
      SessionExpired(:final account) => account.name.value,
      _ => null,
    },
    footer: LegalLinks(onOpen: (document) => context.push(legalPath(document))),
  ),
);

/// Page légale : Retour revient à l'écran précédent, ou à l'accueil après un
/// lien direct.
GoRoute _legalRoute(LegalDocument document) => GoRoute(
  path: legalPath(document),
  builder: (context, state) => LegalPage(
    document: document,
    onClose: () =>
        context.canPop() ? context.pop() : context.go(AppRoutes.welcome),
  ),
);

/// Route publique d'une page légale.
String legalPath(LegalDocument document) => switch (document) {
  LegalDocument.privacyPolicy => AppRoutes.privacyPolicy,
  LegalDocument.legalNotice => AppRoutes.legalNotice,
  LegalDocument.accessibilityStatement => AppRoutes.accessibilityStatement,
};
