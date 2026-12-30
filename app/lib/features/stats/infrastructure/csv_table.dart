import 'dart:convert';

/// Tableau CSV (RFC 4180) en UTF-8, avec la marque d'encodage qu'Excel
/// attend. `null` donne une case vide.
List<int> csvBytes(Iterable<List<Object?>> rows, {required String separator}) {
  final text = StringBuffer('\u{FEFF}');
  for (final row in rows) {
    text
      ..writeAll(row.map((cell) => _cell(cell, separator)), separator)
      ..write('\r\n');
  }
  return utf8.encode(text.toString());
}

final _formulaStart = RegExp(r'^[=+\-@\t\r]');

/// Un texte pris pour une formule serait exécuté par le tableur (OWASP, CSV
/// injection) : une apostrophe le garde en texte.
String _cell(Object? value, String separator) {
  final raw = value is String && _formulaStart.hasMatch(value)
      ? "'$value"
      : '${value ?? ''}';
  final special = raw.contains(RegExp('["\r\n]')) || raw.contains(separator);
  return special ? '"${raw.replaceAll('"', '""')}"' : raw;
}
