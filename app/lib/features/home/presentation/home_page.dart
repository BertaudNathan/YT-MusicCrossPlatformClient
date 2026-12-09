import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

/// Accueil du contenu, réservé aux comptes connectés. Les recommandations et
/// les écoutes récentes arrivent avec l'epic HOME (cahier des charges, 1.1).
class HomePage extends StatelessWidget {
  const new({required this.onSignOut, super.key});

  /// Déconnexion confirmée par l'utilisateur (US-AUTH-05).
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: [_SignOutButton(onSignOut: onSignOut)]),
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

class _SignOutButton extends StatelessWidget {
  const new({required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppIconButton(
      icon: Icons.logout,
      label: l10n.signOutButton,
      onPressed: () async {
        final confirmed = await showConfirmDialog(
          context,
          title: l10n.signOutConfirmTitle,
          message: l10n.signOutConfirmMessage,
          confirmLabel: l10n.signOutButton,
          cancelLabel: l10n.commonCancel,
        );
        if (confirmed) onSignOut();
      },
    );
  }
}
