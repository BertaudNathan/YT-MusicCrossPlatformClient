import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Les données d'écoute ne sortent pas de `features/stats/` (rgpd.md) :
/// le lecteur y touche pour lancer l'enregistrement, le routeur pour informer
/// et les réglages pour laisser le choix.
void main() {
  final sources = [
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        (path: file.path.replaceAll(r'\', '/'), text: file.readAsStringSync()),
  ];

  test('should let few files reach the stats', () {
    final importers = {
      for (final (:path, :text) in sources)
        if (!path.startsWith('lib/features/stats/') &&
            text.contains('ytmusic_client/features/stats/'))
          path,
    };

    expect(importers, {
      'lib/core/routing/app_router.dart',
      'lib/features/player/presentation/full_player_page.dart',
      'lib/features/player/presentation/player_shell.dart',
      'lib/features/settings/presentation/settings_page.dart',
    });
  });

  test('should let only the stats read the listens', () {
    final readers = {
      for (final (:path, :text) in sources)
        if (!path.startsWith('lib/core/infrastructure/database/') &&
            text.toLowerCase().contains('listeningevententries'))
          path,
    };

    expect(readers, {
      'lib/features/stats/infrastructure/drift_listening_store.dart',
    });
  });

  test('should keep the domain free of Flutter and of other features', () {
    for (final (:path, :text) in sources) {
      if (!path.startsWith('lib/features/stats/domain/')) continue;
      final imports = RegExp("import '([^']+)'")
          .allMatches(text)
          .map((match) => match[1]!);
      expect(
        imports,
        everyElement(
          matches(
            RegExp(
              '^package:(meta/|ytmusic_client/(core/domain|features/stats/domain)/)',
            ),
          ),
        ),
        reason: path,
      );
    }
  });
}
