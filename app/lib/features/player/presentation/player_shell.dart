import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/side_navigation.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/auth/presentation/other_spaces_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_notice_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';
import 'package:ytmusic_client/features/lyrics/presentation/lyrics_keeper_provider.dart';
import 'package:ytmusic_client/features/offline/presentation/offline_banner.dart';
import 'package:ytmusic_client/features/offline/presentation/pending_changes_bar.dart';
import 'package:ytmusic_client/features/player/presentation/playback_resume.dart';
import 'package:ytmusic_client/features/player/presentation/player_bar.dart';
import 'package:ytmusic_client/features/player/presentation/player_panel_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_shortcuts.dart';
import 'package:ytmusic_client/features/search/presentation/queue_continuation_provider.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';

/// Pages du compte connecté, avec le mini-lecteur dessous : il reste visible
/// d'une page à l'autre. Les contrôles du système (écran verrouillé,
/// notification, touches média) suivent la lecture tant qu'elle existe. Le
/// bandeau « Hors connexion » et les modifications pas encore synchronisées
/// s'affichent au-dessus du mini-lecteur.
class PlayerShell extends ConsumerWidget {
  const new({
    required this.child,
    this.navigation,
    this.onOpenQueue,
    this.onOpenPlayer,
    super.key,
  });

  final Widget child;

  /// Barre latérale, montrée à côté des pages quand l'écran a la place.
  final Widget? navigation;

  /// Ouvre la file d'attente ; `null` quand on y est déjà.
  final VoidCallback? onOpenQueue;

  /// Ouvre le lecteur plein écran.
  final VoidCallback? onOpenPlayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    _keepRunning(context, ref);
    return PlayerShortcuts(
      child: Column(
        children: [
          Expanded(child: _pages(context)),
          const OfflineBanner(),
          const PendingChangesBar(),
          PlayerBar(onOpenQueue: onOpenQueue, onOpenPlayer: onOpenPlayer),
        ],
      ),
    );
  }

  /// Ce qui tourne tant que le compte est connecté, quelle que soit la page.
  void _keepRunning(BuildContext context, WidgetRef ref) {
    ref
      ..watch(systemControlsLinkProvider)
      // Au lancement, le lecteur retrouve le titre d'avant la relance.
      ..watch(playbackResumeProvider)
      // Ce qui est écouté entre dans l'historique de l'appareil.
      ..watch(listeningRecorderProvider)
      // La file finie, une radio la prolonge.
      ..watch(
        queueContinuationProvider(Localizations.localeOf(context).languageCode),
      )
      // Les titres téléchargés gardent leurs paroles.
      ..watch(
        lyricsKeeperProvider(Localizations.localeOf(context).languageCode),
      )
      // Les données des sessions abandonnées ne restent pas sur l'appareil.
      ..watch(unusedSpacesPurgeProvider)
      // Lu dès l'accueil : le plein écran s'ouvre avec son panneau tel quel.
      ..listen(playerPanelProvider, (_, _) {})
      // Les modifications en attente partent dès que le serveur répond.
      ..listen(outboxReplayProvider, (_, _) {})
      // Et les téléchargements reprennent.
      ..listen(downloadResumeProvider, (_, _) {})
      // La notification suit leur avancement, dans la langue de l'app.
      ..listen(
        downloadSummaryProvider,
        (_, summary) =>
            ref.read(downloadNoticeLinkProvider).follow(summary, context.l10n),
      );
  }

  Widget _pages(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (hasSideNavigation(context)) ?navigation,
      // Gardée quand la barre apparaît ou disparaît.
      Expanded(key: const ValueKey('pages'), child: child),
    ],
  );
}
