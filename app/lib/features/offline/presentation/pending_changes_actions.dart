import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';

/// Renvoie une modification refusée, comme neuve, dès maintenant.
Future<void> retryChange(WidgetRef ref, PendingChange change) async {
  await ref.read(outboxProvider).retry(change.id);
  unawaited(ref.read(outboxReplayProvider.notifier).replay());
}

/// Oublie une modification refusée : la bibliothèque reprend la version du
/// compte à sa synchronisation, lancée aussitôt.
Future<void> forgetChange(
  BuildContext context,
  WidgetRef ref,
  PendingChange change,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = context.l10n.pendingChangeForgotten;
  final sync = ref.read(syncLibraryProvider);
  await ref.read(outboxProvider).remove(change.id);
  messenger.showSnackBar(SnackBar(content: Text(message)));
  unawaited(sync());
}
