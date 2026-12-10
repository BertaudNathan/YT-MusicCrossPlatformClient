import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/byte_size.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

/// Déconnexion confirmée ; [eraseLocalData] si l'utilisateur a coché
/// « Supprimer aussi mes données de cet appareil ».
typedef SignOutCallback = void Function({required bool eraseLocalData});

/// Chaîne connectée, en titre de la barre : le compte de marque choisi sur
/// la page Google y est visible (US-AUTH-04).
class AccountTitle extends StatelessWidget {
  const new(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.homeSignedInAs(name),
    excludeSemantics: true,
    child: Text(name, overflow: TextOverflow.ellipsis),
  );
}

/// Changer de compte (US-AUTH-04) : déconnexion qui garde les données, puis
/// nouveau code ; Google redemande le compte ou la chaîne.
class SwitchAccountButton extends StatelessWidget {
  const new({required this.accountName, required this.onSwitch, super.key});

  final String accountName;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppIconButton(
      icon: Icons.switch_account,
      label: l10n.switchAccountButton,
      onPressed: () async {
        final confirmed = await showConfirmDialog(
          context,
          title: l10n.switchAccountConfirmTitle,
          message: l10n.switchAccountConfirmMessage(accountName),
          confirmLabel: l10n.switchAccountButton,
          cancelLabel: l10n.commonCancel,
        );
        if (confirmed) onSwitch();
      },
    );
  }
}

/// Déconnexion, avec l'option d'effacer les données locales (US-AUTH-05).
class SignOutButton extends StatelessWidget {
  const new({required this.onSignOut, required this.localDataSize, super.key});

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
