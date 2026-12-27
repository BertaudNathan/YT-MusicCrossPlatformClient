import 'package:meta/meta.dart';

/// Notification d'avancement des téléchargements, déjà dans la langue de
/// l'app.
@immutable
final class ProgressNotice {
  const new({required this.title, required this.body, this.fraction});

  final String title;
  final String body;

  /// Part reçue, de 0 à 1, tant que le lot est en route ; `null` une fois
  /// fini.
  final double? fraction;

  /// Le lot est encore en route.
  bool get running => fraction != null;

  @override
  bool operator ==(Object other) =>
      other is ProgressNotice &&
      other.title == title &&
      other.body == body &&
      other.fraction == fraction;

  @override
  int get hashCode => Object.hash(title, body, fraction);
}

/// Notification du système qui suit les téléchargements (Android, iOS,
/// Windows) ; la toucher ouvre la page des téléchargements.
abstract interface class DownloadNotifications {
  /// Affiche [notice], ou met à jour celle déjà affichée. La première fois,
  /// demande la permission là où il le faut.
  Future<void> show(ProgressNotice notice);

  /// Retire la notification.
  Future<void> clear();

  /// Chaque notification touchée, app ouverte ou lancée par elle.
  Stream<void> get opened;
}

/// Aucune notification : le web, Linux, macOS, les tests.
final class NoNotifications implements DownloadNotifications {
  const new();

  @override
  Future<void> show(ProgressNotice notice) async {}

  @override
  Future<void> clear() async {}

  @override
  Stream<void> get opened => const Stream.empty();
}
