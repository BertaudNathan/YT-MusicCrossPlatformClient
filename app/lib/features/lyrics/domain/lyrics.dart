import 'package:meta/meta.dart';

/// Paroles d'un titre, ligne par ligne (US-LYRICS-01).
@immutable
final class Lyrics {
  new({required List<String> lines, this.source})
    : lines = List.unmodifiable(lines);

  /// Lignes dans l'ordre du chant ; une ligne vide sépare deux couplets.
  final List<String> lines;

  /// Mention de la source, à afficher avec les paroles.
  final String? source;
}
