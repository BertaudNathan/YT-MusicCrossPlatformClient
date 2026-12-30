import 'package:ytmusic_client/features/stats/domain/listening_event.dart';

/// Historique d'écoute d'un compte, sur l'appareil seulement (US-STATS-02).
abstract interface class ListeningStore {
  /// Ajoute [event], ou le remplace s'il a déjà été enregistré.
  Future<void> save(ListeningEvent event);

  /// Écoutes de l'année civile [year], de la plus ancienne à la plus récente.
  Future<List<ListeningEvent>> ofYear(int year);

  /// Comme [ofYear], puis de nouveau à chaque changement.
  Stream<List<ListeningEvent>> watchYear(int year);

  /// Années civiles qui ont au moins une écoute, la plus récente d'abord.
  Future<List<int>> years();

  /// Comme [years], puis de nouveau à chaque changement.
  Stream<List<int>> watchYears();

  /// Supprime toutes les écoutes.
  Future<void> clear();

  /// Supprime les écoutes des années avant [year].
  Future<void> removeBefore(int year);
}

/// Première année gardée en [currentYear] : l'année en cours et la
/// précédente (rgpd.md).
int firstKeptYear(int currentYear) => currentYear - 1;
