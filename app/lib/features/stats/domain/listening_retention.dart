import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';

/// Durée pendant laquelle les écoutes sont gardées (US-PRIVACY-05), en années
/// civiles, celle en cours comprise : une année est gardée ou supprimée en
/// entier, comme ses statistiques.
enum ListeningRetention {
  oneYear(1),
  twoYears(2),
  fiveYears(5);

  new(this.years);

  /// Tant que le compte n'a rien choisi (rgpd.md).
  static const ListeningRetention standard = twoYears;

  final int years;

  /// Première année gardée pendant [currentYear].
  int firstYear(int currentYear) => currentYear - years + 1;

  /// Écoutes à supprimer pendant [currentYear].
  ListeningScope expiredIn(int currentYear) =>
      ListensBefore(firstYear(currentYear));
}

/// Durée choisie, gardée avec les données du compte : chacun a la sienne.
abstract interface class ListeningRetentionStore {
  /// Durée enregistrée, ou celle par défaut.
  Future<ListeningRetention> load();

  Future<void> save(ListeningRetention retention);
}
