import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/choice_bar.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/stats_providers.dart';
import 'package:ytmusic_client/features/stats/presentation/yearly_stats_view.dart';

/// Statistiques d'une année (US-STATS-03) : celle en cours, ou une autre
/// année gardée (US-STATS-06). Calculées sur l'appareil, elles s'affichent
/// aussi hors connexion.
class StatsPage extends ConsumerStatefulWidget {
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
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  /// Année choisie ; `null` : celle en cours.
  int? _chosen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.statsTitle)),
      body: SafeArea(
        child: switch (ref.watch(statsYearsProvider)) {
          AsyncData(:final value) => _content(value),
          AsyncError() => _Failed(
            onRetry: () => ref.invalidate(statsYearsProvider),
          ),
          _ => const _Loading(),
        },
      ),
    );
  }

  Widget _content(StatsYears years) {
    // L'année choisie peut avoir été supprimée entre-temps.
    final chosen = years.all.contains(_chosen) ? _chosen : null;
    final year = chosen ?? years.current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (years.all.length > 1)
          ChoiceBar<int>(
            label: context.l10n.statsYearChoice,
            choices: years.all,
            labelOf: (year) => '$year',
            selected: year,
            onSelected: (year) => setState(() => _chosen = year),
          ),
        Expanded(
          child: _Year(
            year: year,
            current: year == years.current,
            onOpenArtist: widget.onOpenArtist,
            onOpenSettings: widget.onOpenSettings,
          ),
        ),
      ],
    );
  }
}

class _Year extends ConsumerWidget {
  const new({
    required this.year,
    required this.current,
    required this.onOpenArtist,
    required this.onOpenSettings,
  });

  final int year;

  /// Année en cours : les nouvelles écoutes s'y ajoutent.
  final bool current;
  final ValueChanged<String> onOpenArtist;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = yearlyStatsProvider(year);
    final consent = ref.watch(listeningConsentProvider);
    return switch (ref.watch(stats)) {
      AsyncData(:final value) when !value.isEmpty => YearlyStatsView(
        stats: value,
        recording: !current || consent == ListeningConsent.allowed,
        onOpenArtist: onOpenArtist,
      ),
      AsyncData() => _NoStats(onOpenSettings: onOpenSettings),
      AsyncError() => _Failed(onRetry: () => ref.invalidate(stats)),
      _ => const _Loading(),
    };
  }
}

class _Failed extends StatelessWidget {
  const new({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: Icons.error_outline,
    message: context.l10n.statsFailed,
    actionLabel: context.l10n.searchRetryButton,
    onAction: onRetry,
  );
}

/// Rien à montrer : pas encore d'écoute, enregistrement refusé, ou appareil
/// qui ne garde rien (web).
class _NoStats extends ConsumerWidget {
  const new({required this.onOpenSettings});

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
