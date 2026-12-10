import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/byte_size.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

/// Déconnexion confirmée ; [eraseLocalData] si l'utilisateur a coché
/// « Supprimer aussi mes données de cet appareil ».
typedef SignOutCallback = void Function({required bool eraseLocalData});

/// Accueil du contenu, réservé aux comptes connectés. Les recommandations et
/// les écoutes récentes arrivent avec l'epic HOME (cahier des charges, 1.1).
class HomePage extends StatelessWidget {
  const new({required this.onSignOut, required this.localDataSize, super.key});

  /// Déconnexion confirmée par l'utilisateur (US-AUTH-05).
  final SignOutCallback onSignOut;

  /// Place occupée par les données locales du compte, ou `null` si
  /// l'appareil n'en garde pas.
  final Future<int?> Function() localDataSize;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          _SignOutButton(onSignOut: onSignOut, localDataSize: localDataSize),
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

class _SignOutButton extends StatelessWidget {
  const new({required this.onSignOut, required this.localDataSize});

  final SignOutCallback onSignOut;
  final Future<int?> Function() localDataSize;

  @override
  Widget build(BuildContext context) => AppIconButton(
    icon: Icons.logout,
    label: context.l10n.signOutButton,
    onPressed: () async {
      final size = await localDataSize();
      if (!context.mounted) return;
      final choice = await _confirm(context, size);
      if (choice != null) onSignOut(eraseLocalData: choice.option);
    },
  );

  Future<ConfirmChoice?> _confirm(BuildContext context, int? size) async {
    final l10n = context.l10n;
    if (size == null) {
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.signOutConfirmTitle,
        message: l10n.signOutConfirmMessage,
        confirmLabel: l10n.signOutButton,
        cancelLabel: l10n.commonCancel,
      );
      return confirmed ? (option: false) : null;
    }
    return await showConfirmWithOptionDialog(
      context,
      title: l10n.signOutConfirmTitle,
      message: l10n.signOutConfirmMessage,
      confirmLabel: l10n.signOutButton,
      cancelLabel: l10n.commonCancel,
      optionLabel: l10n.signOutEraseLabel,
      optionDetail: l10n.signOutEraseDetail(formatByteSize(l10n, size)),
    );
  }
}
