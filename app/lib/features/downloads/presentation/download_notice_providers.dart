import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/routing/app_router.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/downloads/domain/download_batch.dart';
import 'package:ytmusic_client/features/downloads/domain/download_notifications.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_notice.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';

/// Notification d'avancement de la plateforme ; aucune sans le choix de
/// `main.dart` (web, Linux, macOS, tests).
final downloadNotificationsProvider = Provider<DownloadNotifications>(
  (ref) => const NoNotifications(),
);

/// Avancement du lot de téléchargements en cours ou dernier fini ; `null`
/// sans lot.
final NotifierProvider<DownloadSummaryController, DownloadSummary?>
downloadSummaryProvider =
    NotifierProvider<DownloadSummaryController, DownloadSummary?>(
      DownloadSummaryController.new,
    );

/// Suit les téléchargements du compte et leur part reçue.
class DownloadSummaryController extends Notifier<DownloadSummary?> {
  DownloadBatch _batch = DownloadBatch.empty;

  @override
  DownloadSummary? build() {
    ref
      ..listen(downloadsProvider, (_, _) => _follow())
      ..listen(downloadProgressProvider, (_, _) => _follow());
    return null;
  }

  void _follow() {
    final downloads = ref.read(downloadsProvider);
    // Pendant un changement de compte, `value` garde la liste du précédent.
    if (downloads.isLoading) return;
    final now = downloads.value ?? const [];
    _batch = _batch.follow(now);
    state = _batch.summaryOf(
      now,
      ref.read(downloadProgressProvider).value ?? const {},
    );
  }
}

/// Lien entre le lot et la notification ; retire la notification à la
/// déconnexion.
final downloadNoticeLinkProvider = Provider<DownloadNoticeLink>((ref) {
  final link = DownloadNoticeLink(ref.watch(downloadNotificationsProvider));
  ref.listen(authStateProvider, (_, state) {
    if (state is Unauthenticated) link.clear();
  });
  return link;
});

/// Ouvre la page des téléchargements quand la notification est touchée ; à
/// garder écouté par la racine de l'app. Sans session, la garde du routeur
/// mène à la connexion.
final downloadNoticeTapsProvider = Provider<void>((ref) {
  final taps = ref
      .watch(downloadNotificationsProvider)
      .opened
      .listen((_) => ref.read(appRouterProvider).go(AppRoutes.downloads));
  ref.onDispose(taps.cancel);
});
