import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/side_navigation.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/presentation/library_navigation.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Barre latérale des pages du compte, sur un écran large : accueil,
/// recherche, bibliothèque, paramètres et playlists.
class AccountNavigation extends StatelessWidget {
  const new({required this.path, required this.pages, super.key});

  /// Chemin de la page affichée.
  final String path;

  /// Pile des pages à côté de la barre.
  final GlobalKey<NavigatorState> pages;

  @override
  Widget build(BuildContext context) => LibraryNavigation(
    path: path,
    onOpen: (to) => _open(context, to),
    destinations: [
      for (final (to, icon, label) in _destinations(context.l10n))
        SideNavigationTile(
          label: label,
          icon: icon,
          selected: path == to,
          onOpen: () => _open(context, to),
        ),
    ],
  );

  static List<(String, IconData, String)> _destinations(
    AppLocalizations l10n,
  ) => [
    (AppRoutes.home, Icons.home_outlined, l10n.homeTitle),
    (AppRoutes.search, Icons.search, l10n.searchOpenButton),
    (AppRoutes.library, Icons.library_music_outlined, l10n.libraryOpenButton),
    (AppRoutes.settings, Icons.settings_outlined, l10n.settingsOpenButton),
  ];

  /// Ouvre [to] à la place de la page affichée, pour que passer d'une
  /// playlist à l'autre n'empile pas les pages. Une page qui retient le
  /// retour (modifications pas enregistrées) reste dessous, intacte.
  void _open(BuildContext context, String to) {
    if (to == path) return;
    final router = GoRouter.of(context);
    if (_holdsBack()) {
      unawaited(router.push(to));
    } else if (to == AppRoutes.home) {
      router.go(to);
    } else if (router.canPop()) {
      unawaited(router.pushReplacement(to));
    } else {
      unawaited(router.push(to));
    }
  }

  bool _holdsBack() {
    Route<Object?>? shown;
    pages.currentState?.popUntil((route) {
      shown = route;
      return true;
    });
    return shown?.popDisposition == RoutePopDisposition.doNotPop;
  }
}
