import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';

/// Date locale à l'ouverture des statistiques.
final Provider<DateTime> statsTodayProvider = Provider.autoDispose<DateTime>(
  (ref) => localTimeOf(ref.watch(clockProvider).now()),
);

/// Années à consulter : celle en cours, même sans écoute, et les autres
/// années gardées, de la plus récente à la plus ancienne.
typedef StatsYears = ({int current, List<int> all});

/// [StatsYears] du compte connecté (US-STATS-06).
final StreamProvider<StatsYears> statsYearsProvider =
    StreamProvider.autoDispose<StatsYears>((ref) {
      final current = ref.watch(statsTodayProvider).year;
      return ref
          .watch(listeningStoreProvider)
          .watchYears()
          .map(
            (years) => (
              current: current,
              all: {current, ...years}.toList()..sort((a, b) => b - a),
            ),
          );
    });

/// Statistiques d'une année pour le compte connecté (US-STATS-03), refaites
/// à chaque écoute enregistrée. Lues sur l'appareil seulement.
final StreamProviderFamily<YearlyStats, int> yearlyStatsProvider =
    StreamProvider.autoDispose.family<YearlyStats, int>(
      (ref, year) => ref
          .watch(listeningStoreProvider)
          .watchYear(year)
          .map((events) => const YearlyStatsCalculator()(year, events)),
    );
