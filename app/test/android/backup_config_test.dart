import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// offline.md : les données de l'app (bases, titres téléchargés) sont exclues
// des sauvegardes cloud et du transfert vers un autre appareil.
const _main = 'android/app/src/main';

void main() {
  test('should refuse Android backups', () {
    final manifest = File('$_main/AndroidManifest.xml').readAsStringSync();

    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('android:fullBackupContent="false"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
  });

  test('should keep every folder out of cloud and device transfers', () {
    final xml = File('$_main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();

    for (final way in ['cloud-backup', 'device-transfer']) {
      final rules = xml.split('<$way>').last.split('</$way>').first;
      for (final domain in ['root', 'file', 'database', 'sharedpref']) {
        expect(rules, contains('<exclude domain="$domain" path="." />'));
      }
      expect(rules, isNot(contains('<include')));
    }
  });
}
