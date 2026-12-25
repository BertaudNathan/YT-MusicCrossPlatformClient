import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_creation_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_dialog.dart';

/// Ouvre la création d'une playlist (US-PLAYLIST-01) dans une boîte de
/// dialogue : « Créer une playlist » quand l'écran a la place, « + » sinon.
/// La playlist est gardée sur l'appareil, même hors-ligne, puis envoyée.
class CreatePlaylistButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AdaptiveActionButton(
    icon: Icons.add,
    label: context.l10n.libraryCreatePlaylist,
    variant: AppButtonVariant.primary,
    onPressed: () => unawaited(_open(context, ref)),
  );

  static Future<void> _open(BuildContext context, WidgetRef ref) async {
    final created = await showPlaylistDialog(
      context,
      ref,
      title: context.l10n.playlistCreateTitle,
      onSubmit: (draft) => createPlaylist(ref, draft),
    );
    if (created == null || !context.mounted) return;
    _announce(context, created);
  }

  // La boîte de dialogue fermée, rien d'autre ne dit que la playlist existe.
  static void _announce(BuildContext context, PlaylistDraft created) {
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        context.l10n.playlistCreatedAnnouncement(created.title.value),
        Directionality.of(context),
      ),
    );
  }
}
