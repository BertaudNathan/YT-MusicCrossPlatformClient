import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/domain/retrospective.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/retrospective_story.dart';
import 'package:ytmusic_client/features/stats/presentation/stats_providers.dart';
import 'package:ytmusic_client/features/stats/presentation/stats_states.dart';

/// « Mon année en musique » (US-STATS-04), faite des seules écoutes gardées
/// sur l'appareil : elle s'affiche aussi hors connexion.
class RetrospectivePage extends ConsumerWidget {
  const new({required this.year, required this.onOpenStats, super.key});

  final int year;

  /// Ouvre les statistiques, quand il n'y a pas de rétrospective à montrer.
  final VoidCallback onOpenStats;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: PageHeading(context.l10n.retrospectiveTitle)),
    body: SafeArea(child: _body(context, ref)),
  );

  Widget _body(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(statsTodayProvider);
    if (!isRetrospectiveReady(year, today: today)) {
      return _message(context, l10n.retrospectiveTooSoon('$year'));
    }
    if (ref.watch(openSpaceProvider).isLoading) return const StatsLoading();
    final stats = yearlyStatsProvider(year);
    final consent = ref.watch(listeningConsentProvider);
    final images = ref.watch(statsArtworksProvider(year));
    // La recherche sur l'appareil d'abord : une miniature n'est demandée que
    // pour une pochette qu'il ne connaît pas (ADR 0036).
    final searching = !images.hasValue && !images.hasError;
    return switch (ref.watch(stats)) {
      AsyncData(:final value) when !value.isEmpty && searching =>
        const StatsLoading(),
      AsyncData(:final value) when !value.isEmpty => RetrospectiveStory(
        stats: value,
        artworks: images.value ?? const StatsArtworks(),
        recording: year < today.year || consent == ListeningConsent.allowed,
      ),
      AsyncData() => _message(context, l10n.retrospectiveEmpty('$year')),
      AsyncError() => StatsFailed(onRetry: () => ref.invalidate(stats)),
      _ => const StatsLoading(),
    };
  }

  Widget _message(BuildContext context, String message) => StateMessage(
    icon: Icons.auto_awesome,
    message: message,
    actionLabel: context.l10n.settingsOpenStats,
    onAction: onOpenStats,
  );
}
