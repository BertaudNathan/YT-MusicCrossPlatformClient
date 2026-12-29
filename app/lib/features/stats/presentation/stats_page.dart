import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/stats_providers.dart';
import 'package:ytmusic_client/features/stats/presentation/yearly_stats_view.dart';

/// Statistiques de l'année en cours (US-STATS-03), calculées sur l'appareil :
/// elles s'affichent aussi hors connexion.
class StatsPage extends ConsumerWidget {
  const new({
    required this.onOpenArtist,
    required this.onOpenSettings,
    super.key,
  });

  /// Ouvre la page d'un artiste, d'après son identifiant.
  final ValueChanged<String> onOpenArtist;

  /// Ouvre les paramètres, pour activer l'historique d'écoute.
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stats = ref.watch(yearlyStatsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.statsTitle)),
      body: SafeArea(
        child: switch (stats) {
          AsyncData(:final value) when !value.isEmpty => YearlyStatsView(
            stats: value,
            recording:
                ref.watch(listeningConsentProvider) == ListeningConsent.allowed,
            onOpenArtist: onOpenArtist,
          ),
          AsyncData(:final value) => _NoStats(
            stats: value,
            onOpenSettings: onOpenSettings,
          ),
          AsyncError() => StateMessage(
            icon: Icons.error_outline,
            message: l10n.statsFailed,
            actionLabel: l10n.searchRetryButton,
            onAction: () => ref.invalidate(yearlyStatsProvider),
          ),
          _ => const _Loading(),
        },
      ),
    );
  }
}

/// Rien à montrer : pas encore d'écoute, enregistrement refusé, ou appareil
/// qui ne garde rien (web).
class _NoStats extends ConsumerWidget {
  const new({required this.stats, required this.onOpenSettings});

  final YearlyStats stats;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(openSpaceProvider).isLoading) return const _Loading();
    final l10n = context.l10n;
    return switch (ref.watch(listeningConsentProvider)) {
      ListeningConsent.refused => StateMessage(
        icon: Icons.history_toggle_off,
        message: l10n.statsOffTitle,
        detail: l10n.statsOffDetail,
        actionLabel: l10n.statsOpenSettings,
        onAction: onOpenSettings,
      ),
      ListeningConsent.unavailable => StateMessage(
        icon: Icons.bar_chart,
        message: l10n.statsUnavailable,
      ),
      _ => StateMessage(
        icon: Icons.bar_chart,
        message: l10n.statsEmptyTitle,
        detail: l10n.statsEmptyDetail,
      ),
    };
  }
}

class _Loading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Center(
    child: CircularProgressIndicator(semanticsLabel: context.l10n.statsLoading),
  );
}
