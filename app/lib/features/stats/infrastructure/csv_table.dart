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

/// Là où une formule peut commencer : au début du texte, ou après ce qu'un
/// tableur peut prendre pour une fin de case.
final _formulaStart = RegExp(r'(^|[,;\t\r\n])([\s"]*)(?=[=+\-@])');

/// Un texte pris pour une formule serait exécuté par le tableur (OWASP, CSV
/// injection) : une apostrophe le garde en texte. Les guillemets ne suffisent
/// pas : un tableur qui attend un autre séparateur coupe dans le texte.
String _cell(Object? value, String separator) {
  final raw = value is String
      ? value.replaceAllMapped(_formulaStart, (m) => "${m[1]}${m[2]}'")
      : '${value ?? ''}';
  final special = raw.contains(RegExp('["\r\n]')) || raw.contains(separator);
  return special ? '"${raw.replaceAll('"', '""')}"' : raw;
}
