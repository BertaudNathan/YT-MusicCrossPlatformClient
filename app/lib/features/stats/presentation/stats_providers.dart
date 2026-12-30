import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/infrastructure/drift_stats_artworks.dart';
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

/// Écoutes d'une année pour le compte connecté, la plus récente d'abord
/// (US-PRIVACY-04).
final StreamProviderFamily<List<ListeningEvent>, int> listensProvider =
    StreamProvider.autoDispose.family<List<ListeningEvent>, int>(
      (ref, year) => ref
          .watch(listeningStoreProvider)
          .watchYear(year)
          .map((listens) => listens.reversed.toList()),
    );

/// Images des classements, cherchées dans l'espace du compte ; sans espace
/// (web), aucune n'est connue.
final Provider<StatsArtworkFinder?> statsArtworkFinderProvider =
    Provider.autoDispose<StatsArtworkFinder?>((ref) {
      final (:db, account: _) = ref.watch(readySpaceProvider);
      return db == null ? null : DriftStatsArtworks(db);
    });

/// Images des classements d'une année (US-STATS-04).
final FutureProviderFamily<StatsArtworks, int> statsArtworksProvider =
    FutureProvider.autoDispose.family<StatsArtworks, int>((ref, year) async {
      final finder = ref.watch(statsArtworkFinderProvider);
      final stats = await ref.watch(yearlyStatsProvider(year).future);
      return await finder?.of(stats) ?? const StatsArtworks();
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
