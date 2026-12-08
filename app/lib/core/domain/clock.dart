/// Source de l'heure courante, remplaçable dans les tests.
abstract interface class Clock {
  /// Instant courant, en UTC.
  DateTime now();
}

/// Horloge réelle du système.
final class SystemClock implements Clock {
  /// Crée l'horloge du système.
  const new();

  @override
  DateTime now() => DateTime.now().toUtc();
}

/// Attente d'une durée, remplaçable dans les tests
/// (`Future.delayed` par défaut).
typedef Delay = Future<void> Function(Duration duration);
