import 'dart:io';

import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/infrastructure/native_space_files.dart';
import 'package:ytmusic_client/features/auth/infrastructure/space_database_opener.dart';

/// Bases chiffrées par SQLite3MultipleCiphers sur les plateformes natives,
/// une par espace : `<root>/spaces/<SpaceId>/space.sqlite` (ADR 0006).
final class NativeSpaceDatabaseOpener implements SpaceDatabaseOpener {
  const new({
    required this._root,
    required this._clock,
    this._hasCipher = sqliteHasCipher,
  });

  final Directory _root;
  final Clock _clock;
  final bool Function() _hasCipher;

  @override
  Future<Result<SpaceDatabase, SpaceFailure>> open(AccountSpace space) async {
    // Un SQLite sans chiffrement (repli sur celui du système) écrirait en
    // clair : on refuse plutôt que d'ouvrir.
    if (!_hasCipher()) return const Err(SpaceFailure.unencrypted);
    final File file;
    try {
      file = File('${spaceDirectory(_root, space.id).path}/space.sqlite');
      await file.parent.create(recursive: true);
    } on FileSystemException {
      return const Err(SpaceFailure.storage);
    }
    final passphrase = space.key.passphrase;
    final db = SpaceDatabase(
      NativeDatabase.createInBackground(
        file,
        setup: (raw) => raw.execute("PRAGMA key = '$passphrase';"),
      ),
    );
    try {
      await db.markOpened(_clock.now());
      return Success(db);
    } on Exception {
      await db.close();
      return const Err(SpaceFailure.unreadable);
    }
  }
}

/// La bibliothèque SQLite chargée est-elle SQLite3MultipleCiphers ? Seule
/// celle-ci connaît `PRAGMA cipher`.
bool sqliteHasCipher() {
  final probe = sqlite3.openInMemory();
  try {
    return probe.select('PRAGMA cipher;').isNotEmpty;
  } finally {
    probe.close();
  }
}
