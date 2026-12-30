import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_ids.dart';

/// Écoutes visées par une suppression (US-PRIVACY-04).
@immutable
sealed class ListeningScope {
  const new();

  /// Vrai si [event] en fait partie.
  bool covers(ListeningEvent event);
}

/// Une seule écoute.
final class OneListen extends ListeningScope {
  const new(this.id);

  final ListeningEventId id;

  @override
  bool covers(ListeningEvent event) => event.id == id;
}

/// Les écoutes d'une année civile, à l'heure locale de chacune.
final class ListensOfYear extends ListeningScope {
  const new(this.year);

  final int year;

  @override
  bool covers(ListeningEvent event) => event.year == year;
}

/// Les écoutes des années civiles avant [year] (US-PRIVACY-05).
final class ListensBefore extends ListeningScope {
  const new(this.year);

  final int year;

  @override
  bool covers(ListeningEvent event) => event.year < year;
}

/// Tout l'historique du compte.
final class EveryListen extends ListeningScope {
  const new();

  @override
  bool covers(ListeningEvent event) => true;
}
