import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Donne au navigateur (titre de l'onglet) et au système le nom de la page
/// affichée, y compris quand on revient à la précédente (WCAG 2.4.2).
class DocumentTitle extends StatefulWidget {
  const new({required this.router, required this.child, super.key});

  final GoRouter router;
  final Widget child;

  @override
  State<DocumentTitle> createState() => _DocumentTitleState();
}

class _DocumentTitleState extends State<DocumentTitle> {
  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_onPage);
  }

  @override
  void didUpdateWidget(DocumentTitle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.router == oldWidget.router) return;
    oldWidget.router.routerDelegate.removeListener(_onPage);
    widget.router.routerDelegate.addListener(_onPage);
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_onPage);
    super.dispose();
  }

  /// Le routeur prévient parfois pendant la construction de l'écran : le nom
  /// attend la fin de l'image.
  void _onPage() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) setState(() {});
      })
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => Title(
    title: _title(context.l10n),
    color: Theme.of(context).primaryColor,
    child: widget.child,
  );

  String _title(AppLocalizations l10n) {
    final pages = widget.router.routerDelegate.currentConfiguration;
    final page = pages.isEmpty ? null : pageNameOf(pages.last.route.path, l10n);
    return page == null
        ? l10n.appTitle
        : l10n.documentTitle(page, l10n.appTitle);
  }
}

/// Nom de la page de la route [path] (son modèle, sans identifiant) ; `null`
/// pour l'accueil public et le démarrage, qui portent le nom de l'app.
String? pageNameOf(String path, AppLocalizations l10n) => switch (path) {
  AppRoutes.signIn => l10n.signInTitle,
  AppRoutes.home => l10n.homeTitle,
  AppRoutes.search => l10n.searchTitle,
  AppRoutes.library => l10n.libraryTitle,
  AppRoutes.queue => l10n.queueTitle,
  AppRoutes.player => l10n.documentPlayer,
  AppRoutes.settings => l10n.settingsTitle,
  AppRoutes.stats => l10n.statsTitle,
  AppRoutes.listeningHistory => l10n.listeningHistoryTitle,
  AppRoutes.retrospective => l10n.retrospectiveTitle,
  AppRoutes.album => l10n.documentAlbum,
  AppRoutes.artist => l10n.documentArtist,
  AppRoutes.liked => l10n.likedPlaylistTitle,
  AppRoutes.playlist => l10n.documentPlaylist,
  AppRoutes.pendingChanges => l10n.pendingChangesTitle,
  AppRoutes.downloads => l10n.libraryDownloadsTab,
  AppRoutes.privacyPolicy => l10n.legalPrivacyTitle,
  AppRoutes.legalNotice => l10n.legalNoticeTitle,
  AppRoutes.accessibilityStatement => l10n.legalAccessibilityTitle,
  _ => null,
};
