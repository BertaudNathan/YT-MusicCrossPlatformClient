import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_track_of.dart';
import 'package:ytmusic_client/features/library/presentation/library_arrangement_providers.dart';
import 'package:ytmusic_client/features/library/presentation/library_toolbar.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_frame.dart';
import 'package:ytmusic_client/features/search/presentation/track_actions.dart';

/// Titres téléchargés (US-OFFLINE-02), finis, en cours ou en échec, du
/// dernier demandé au premier ou dans l'ordre choisi ; un titre touché les
/// lit à partir de lui, réseau ou non.
class LibraryDownloadList extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloads = ref.watch(downloadsProvider).value ?? const <Download>[];
    if (downloads.isEmpty) return const _NothingDownloaded();
    final arrangement = ref.watch(
      libraryArrangementProvider(LibraryTab.downloads),
    );
    final shown = arrangement.apply(
      [for (final download in downloads) ?resultOfDownload(download.track)],
      title: (track) => track.title,
      creator: (track) => track.artists.isEmpty
          ? null
          : [for (final artist in track.artists) artist.name].join(', '),
    );
    if (shown.isEmpty) return LibraryNoMatch(arrangement: arrangement);
    final actions = trackActionsOn(context, ref, shown);
    return readableWidth(
      ListView.builder(
        itemCount: shown.length,
        itemBuilder: (context, index) =>
            trackTileOf(context, actions, shown[index]),
      ),
    );
  }
}

/// Rien de téléchargé, ou rien ne peut l'être : le navigateur (web).
class _NothingDownloaded extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supported = ref.watch(downloadPlatformProvider).supported;
    return StateMessage(
      icon: supported ? Icons.download_outlined : Icons.info_outline,
      message: supported
          ? context.l10n.libraryNoDownloads
          : context.l10n.downloadUnsupported,
    );
  }
}
