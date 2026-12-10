import 'package:material_ui/material_ui.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AccountTitle(accountName),
        actions: [
          SwitchAccountButton(
            accountName: accountName,
            onSwitch: onSwitchAccount,
          ),
          SignOutButton(onSignOut: onSignOut, localDataSize: localDataSize),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Semantics(
            header: true,
            child: Text(
              context.l10n.homeTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
      ),
    );
  }
}
