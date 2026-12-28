import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Fichiers natifs non exécutés par les tests Dart : on vérifie qu'ils disent
// ce que les téléchargements demandent (ADR 0028, offline.md).
void main() {
  final delegate = File('ios/Runner/AppDelegate.swift').readAsStringSync();

  test('should hand finished background downloads to the plugin', () {
    expect(delegate, contains('BDPlugin.handleEventsForBackgroundURLSession('));
  });

  test('should keep the account spaces out of iCloud backups', () {
    expect(delegate, contains('appendingPathComponent("spaces"'));
    expect(delegate, contains('isExcludedFromBackup = true'));
  });
}
