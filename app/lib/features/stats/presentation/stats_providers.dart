import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';

/// Statistiques de l'année en cours pour le compte connecté (US-STATS-03),
/// refaites à chaque écoute enregistrée. Lues sur l'appareil seulement.
final StreamProvider<YearlyStats> yearlyStatsProvider =
    StreamProvider.autoDispose<YearlyStats>((ref) {
      final year = localYearOf(ref.watch(clockProvider).now());
      return ref
          .watch(listeningStoreProvider)
          .watchYear(year)
          .map((events) => const YearlyStatsCalculator()(year, events));
    });
