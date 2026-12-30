import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';

/// Ce que l'utilisateur emporte (US-PRIVACY-03).
enum ListeningExportFormat {
  /// Tout, sans perte : écoutes et statistiques.
  json,

  /// Les écoutes, pour un tableur.
  listensCsv,

  /// Les statistiques de chaque année gardée, pour un tableur.
  statsCsv,
}

/// Données d'écoute du compte, prêtes à être écrites dans un fichier.
@immutable
final class ListeningExport {
  const new({
    required this.exportedAt,
    required this.events,
    required this.years,
  });

  /// Moment de l'export, en UTC.
  final DateTime exportedAt;

  /// Toutes les écoutes gardées, de la plus ancienne à la plus récente.
  final List<ListeningEvent> events;

  /// Statistiques de chaque année gardée, dans l'ordre.
  final List<YearlyStats> years;
}

/// Fichier à enregistrer.
@immutable
final class ExportFile {
  const new({required this.name, required this.mimeType, required this.bytes});

  final String name;
  final String mimeType;
  final List<int> bytes;
}

/// Met les données d'écoute en forme.
abstract interface class ListeningExportEncoder {
  ExportFile encode(ListeningExport export, ListeningExportFormat format);
}

/// Enregistre un fichier là où l'utilisateur le choisit.
abstract interface class ExportFileSaver {
  /// Demande où, dans une fenêtre intitulée [title]. Rend `false` si
  /// l'utilisateur renonce ; lève une erreur si le fichier n'a pas pu être
  /// écrit.
  Future<bool> save(ExportFile file, {required String title});
}
