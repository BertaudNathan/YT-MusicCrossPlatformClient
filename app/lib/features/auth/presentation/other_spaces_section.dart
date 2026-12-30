import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/byte_size.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/auth/application/other_spaces.dart';
import 'package:ytmusic_client/features/auth/presentation/other_spaces_providers.dart';

/// Données des autres sessions gardées sur l'appareil (US-PRIVACY-07), sans
/// dire de qui. Absente quand il n'y en a pas.
class OtherSpacesSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spaces = ref.watch(otherSpacesProvider).value ?? const [];
    if (spaces.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(context.l10n.otherSessionsTitle),
        for (final space in spaces) _SpaceTile(space, key: ValueKey(space.id)),
      ],
    );
  }
}

class _SpaceTile extends ConsumerWidget {
  const new(this.space, {super.key});

  final LockedSpace space;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat.yMMMd(locale).format(space.lastUsedAt.toLocal());
    return ListTile(
      title: Text(l10n.otherSession),
      subtitle: Text(
        l10n.otherSessionDetail(date, formatByteSize(l10n, space.bytes)),
      ),
      trailing: AppIconButton(
        icon: Icons.delete_outline,
        label: l10n.otherSessionDelete(date),
        onPressed: () => unawaited(_delete(context, ref)),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.otherSessionDeleteTitle,
      message: l10n.otherSessionDeleteMessage,
      confirmLabel: l10n.listeningEraseConfirm,
      cancelLabel: l10n.commonCancel,
    );
    if (!confirmed || !context.mounted) return;
    final erased = await ref.read(eraseOtherSpaceProvider)(space.id);
    if (context.mounted) ref.invalidate(otherSpacesProvider);
    if (!messenger.mounted) return;
    final message = erased
        ? l10n.otherSessionDeleted
        : l10n.listeningDeleteFailed;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
