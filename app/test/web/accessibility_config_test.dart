import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// accessibilite.md : l'app installée depuis le navigateur suit l'orientation
// de l'appareil (WCAG 1.3.4) et porte son vrai nom avant même de démarrer.
void main() {
  test('should let the installed app turn with the device', () {
    final manifest = jsonDecode(
      File('web/manifest.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    expect(manifest['orientation'], 'any');
    expect(manifest['name'], 'YT Music Client');
  });

  test('should name the page and its language before the app starts', () {
    final page = File('web/index.html').readAsStringSync();

    expect(page, contains('<html lang="en">'));
    expect(page, contains('<title>YT Music Client</title>'));
  });
}
