import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/side_navigation.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/home/presentation/home_account_actions.dart';

export 'package:ytmusic_client/features/home/presentation/home_account_actions.dart'
    show SignOutCallback;

/// Accueil du contenu, réservé aux comptes connectés. Les recommandations et
/// les écoutes récentes arrivent avec l'epic HOME (cahier des charges, 1.1).
class HomePage extends StatelessWidget {
  const new({
    required this.accountName,
    required this.onSignOut,
    required this.onSwitchAccount,
    required this.localDataSize,
    required this.onSearch,
    required this.onOpenLibrary,
    required this.onOpenSettings,
    super.key,
  });

  /// Nom de la chaîne connectée.
  final String accountName;

  /// Déconnexion confirmée par l'utilisateur (US-AUTH-05).
  final SignOutCallback onSignOut;

  /// Changement de compte confirmé (US-AUTH-04).
  final VoidCallback onSwitchAccount;

  /// Place occupée par les données locales du compte, ou `null` si
  /// l'appareil n'en garde pas.
  final Future<int?> Function() localDataSize;

  /// Ouvre la recherche (US-SEARCH-01).
  final VoidCallback onSearch;

  /// Ouvre la bibliothèque (US-LIBRARY-01).
  final VoidCallback onOpenLibrary;

  /// Ouvre les réglages d'affichage (US-SETTINGS-01 à 03).
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AccountTitle(accountName),
        actions: [
          // Déjà dans la barre latérale sur un écran large.
          if (!hasSideNavigation(context)) ..._pages(context),
          SwitchAccountButton(
            accountName: accountName,
            onSwitch: onSwitchAccount,
          ),
          SignOutButton(onSignOut: onSignOut, localDataSize: localDataSize),
        ],
      ),
      body: const SafeArea(child: _HomeTitle()),
    );
  }

  List<Widget> _pages(BuildContext context) => [
    AppIconButton(
      icon: Icons.search,
      label: context.l10n.searchOpenButton,
      onPressed: onSearch,
    ),
    AppIconButton(
      icon: Icons.library_music_outlined,
      label: context.l10n.libraryOpenButton,
      onPressed: onOpenLibrary,
    ),
    AppIconButton(
      icon: Icons.settings_outlined,
      label: context.l10n.settingsOpenButton,
      onPressed: onOpenSettings,
    ),
  ];
}

class _HomeTitle extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Center(
    child: AppHeading(
      level: 1,
      child: Text(
        context.l10n.homeTitle,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    ),
  );
}
