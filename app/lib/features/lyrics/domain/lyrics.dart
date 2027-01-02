import 'package:meta/meta.dart';

/// Ligne de paroles ; un texte vide sépare deux couplets.
@immutable
final class LyricsLine {
  const new(this.text, {this.start});

  final String text;

  /// Début de la ligne dans le titre, si les paroles sont minutées.
  final Duration? start;
}

/// Paroles d'un titre, ligne par ligne (US-LYRICS-01) : toutes minutées, dans
/// l'ordre du titre, ou aucune.
@immutable
final class Lyrics {
  new({required List<LyricsLine> lines, this.source})
    : lines = List.unmodifiable(lines);

  final List<LyricsLine> lines;

  /// Mention de la source, à afficher avec les paroles.
  final String? source;

  /// Peuvent-elles suivre la musique (US-LYRICS-02) ?
  bool get timed => lines.isNotEmpty && lines.first.start != null;

  /// Ligne chantée à [position] ; `null` avant la première, ou sans minutage.
  int? lineAt(Duration position) {
    final line = lines.lastIndexWhere((line) {
      final start = line.start;
      return start != null && start <= position;
    });
    return line < 0 ? null : line;
  }
}
