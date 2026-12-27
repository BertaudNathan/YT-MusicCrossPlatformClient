import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// securite.md (A02) : HTTPS uniquement. Seul le build debug parle en clair au
// serveur de développement, sur la machine elle-même (adb reverse, émulateur).
const _main = 'android/app/src/main';
const _debug = 'android/app/src/debug';
const _config = 'res/xml/network_security_config.xml';

String _read(String path) => File(path).readAsStringSync();

// Le groupe 1 n'est pas facultatif : il existe dans chaque correspondance.
Iterable<String> _domains(String xml) =>
    RegExp('<domain[^>]*>([^<]+)</domain>')
        .allMatches(xml)
        .map((m) => m.group(1)!.trim());

void main() {
  test('should use the network security config in every build', () {
    expect(
      _read('$_main/AndroidManifest.xml'),
      contains('android:networkSecurityConfig="@xml/network_security_config"'),
    );
  });

  test('should allow cleartext only on the device itself in release', () {
    final xml = _read('$_main/$_config');

    expect(xml, contains('<base-config cleartextTrafficPermitted="false"'));
    // Serveur local de just_audio, pour les titres téléchargés (ADR 0028).
    expect(_domains(xml), ['127.0.0.1']);
  });

  test('should allow cleartext only to this machine in debug builds', () {
    final xml = _read('$_debug/$_config');

    expect(xml, contains('<base-config cleartextTrafficPermitted="false"'));
    expect(_domains(xml).toSet(), {'127.0.0.1', 'localhost', '10.0.2.2'});
  });
}
