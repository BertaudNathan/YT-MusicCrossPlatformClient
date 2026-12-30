import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_storage_header.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_track_of.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_frame.dart';
import 'package:ytmusic_client/features/search/presentation/track_actions.dart';

/// Tous les téléchargements du compte, ouverts par la notification
/// d'avancement : en cours, en échec, puis téléchargés, chacun du dernier
/// demandé au premier, sous l'espace occupé. Un titre touché lit sa section
/// depuis lui.
class DownloadsPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final downloads = ref.watch(downloadsProvider).value ?? const <Download>[];
    return Scaffold(
      appBar: AppBar(title: PageHeading(l10n.libraryDownloadsTab)),
      body: downloads.isEmpty
          ? _Nothing(supported: ref.watch(downloadPlatformProvider).supported)
          : readableWidth(
              ListView(
                children: [
                  DownloadStorageHeader(downloads: downloads),
                  for (final (statuses, title) in [
                    ({DownloadStatus.waiting}, l10n.downloadsSectionActive),
                    (
                      {DownloadStatus.failed, DownloadStatus.noRoom},
                      l10n.downloadsSectionFailed,
                    ),
                    ({DownloadStatus.done}, l10n.downloadsSectionDone),
                  ])
                    ..._section(
                      context,
                      ref,
                      downloads,
                      statuses: statuses,
                      title: title,
                    ),
                ],
              ),
            ),
    );
  }

  /// Titre de section et titres dans l'un des états [statuses], rien s'il n'y
  /// en a aucun.
  static List<Widget> _section(
    BuildContext context,
    WidgetRef ref,
    List<Download> downloads, {
    required Set<DownloadStatus> statuses,
    required String Function(int count) title,
  }) {
    final tracks = <TrackResult>[
      for (final download in downloads)
        if (statuses.contains(download.status))
          ?resultOfDownload(download.track),
    ];
    if (tracks.isEmpty) return const [];
    final actions = trackActionsOn(context, ref, tracks);
    return [
      SectionHeader(title(tracks.length)),
      for (final track in tracks) trackTileOf(context, actions, track),
    ];
  }
}

/// Rien de téléchargé, ou rien ne peut l'être : le navigateur (web).
class _Nothing extends StatelessWidget {
  const new({required this.supported});

  final bool supported;

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: supported ? Icons.download_outlined : Icons.info_outline,
    message: supported
        ? context.l10n.libraryNoDownloads
        : context.l10n.downloadUnsupported,
  );
}
