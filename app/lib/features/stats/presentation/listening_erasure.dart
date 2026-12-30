import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';

/// Supprime [scope] après confirmation (US-PRIVACY-04), puis dit si c'est
/// fait : [done], ou l'échec.
Future<void> confirmErasure(
  BuildContext context,
  WidgetRef ref,
  ListeningScope scope, {
  required String title,
  required String message,
  required String done,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  // Pris avant la question : la réponse vaut pour ce compte, pas pour celui
  // qui se connecterait entre-temps.
  final erase = ref.read(eraseListeningProvider);
  final confirmed = await showConfirmDialog(
    context,
    title: title,
    message: message,
    confirmLabel: l10n.listeningEraseConfirm,
    cancelLabel: l10n.commonCancel,
  );
  if (!confirmed) return;
  final erased = await erase(scope);
  if (!messenger.mounted) return;
  messenger.showSnackBar(
    SnackBar(content: Text(erased ? done : l10n.listeningDeleteFailed)),
  );
}
