import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Toute langue a toutes les clés du modèle, avec les mêmes paramètres
/// (docs/conventions/i18n.md).
Map<String, Object?> _arb(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, Object?>;

Set<String> _messages(Map<String, Object?> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

Set<String> _placeholders(String message) =>
    RegExp(r'\{(\w+)\s*[,}]')
        .allMatches(message)
        .map((m) => m.group(1)!)
        .toSet();

void main() {
  final template = _arb('en');
  final languages = Directory('lib/l10n')
      .listSync()
      .map((entry) => entry.uri.pathSegments.last)
      .where((name) => name.startsWith('app_') && name.endsWith('.arb'))
      .map((name) => name.substring(4, name.length - 4))
      .where((language) => language != 'en');

  test('should describe every message of the template', () {
    final undescribed = _messages(template)
        .where((key) => template['@$key'] is! Map);

    expect(undescribed, isEmpty);
  });

  for (final language in languages) {
    test('should translate every message in $language', () {
      final arb = _arb(language);

      expect(_messages(arb), _messages(template));
    });

    test('should keep the parameters of every message in $language', () {
      final arb = _arb(language);
      final mismatches = _messages(template).where(
        (key) =>
            arb[key] is String &&
            !setEquals(
              _placeholders(arb[key]! as String),
              _placeholders(template[key]! as String),
            ),
      );

      expect(mismatches, isEmpty);
    });
  }
}

bool setEquals(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);
