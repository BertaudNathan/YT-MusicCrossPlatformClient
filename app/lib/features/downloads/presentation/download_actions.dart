import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';

/// Télécharge [tracks] pour les écouter sans réseau (US-OFFLINE-02), ou dit
/// pourquoi c'est impossible : sur le web, hors connexion, ou avant
/// l'ouverture de l'espace du compte.
void downloadTracks(
  BuildContext context,
  WidgetRef ref,
  List<DownloadTrack> tracks,
) {
  final l10n = context.l10n;
  final manager = ref.read(downloadManagerProvider).value;
  final offline =
      ref.read(connectivityStatusProvider).value == ConnectivityStatus.offline;
  if (!ref.read(downloadPlatformProvider).supported) {
    return _say(context, l10n.downloadUnsupported);
  }
  if (offline) return _say(context, l10n.downloadOffline);
  if (manager == null) return _say(context, l10n.downloadUnavailable);
  unawaited(manager.request(tracks));
  _say(context, l10n.downloadsStarted(tracks.length));
}

/// Retire ces téléchargements de l'appareil, finis ou en cours.
void removeDownloads(BuildContext context, WidgetRef ref, Set<DownloadId> ids) {
  final manager = ref.read(downloadManagerProvider).value;
  if (manager == null) return _say(context, context.l10n.downloadUnavailable);
  unawaited(manager.remove(ids));
  _say(context, context.l10n.downloadsRemoved(ids.length));
}

/// Action de téléchargement du menu de [track], selon son état [status].
MenuAction downloadActionOf(
  BuildContext context,
  WidgetRef ref,
  DownloadTrack track,
  DownloadStatus? status,
) {
  final l10n = context.l10n;
  void remove() => removeDownloads(context, ref, {track.id});
  return switch (status) {
    null || DownloadStatus.failed || DownloadStatus.noRoom => MenuAction(
      label: l10n.trackDownload,
      icon: Icons.download_outlined,
      onSelected: () => downloadTracks(context, ref, [track]),
    ),
    DownloadStatus.waiting => MenuAction(
      label: l10n.trackDownloadCancel,
      icon: Icons.cancel_outlined,
      onSelected: remove,
    ),
    DownloadStatus.done => MenuAction(
      label: l10n.trackDownloadRemove,
      icon: Icons.delete_outline,
      onSelected: remove,
    ),
  };
}

// Un SnackBar est aussi annoncé aux lecteurs d'écran.
void _say(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
