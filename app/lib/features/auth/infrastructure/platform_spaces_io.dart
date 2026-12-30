import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/domain/space_files.dart';
import 'package:ytmusic_client/features/auth/infrastructure/native_space_database_opener.dart';
import 'package:ytmusic_client/features/auth/infrastructure/native_space_files.dart';
import 'package:ytmusic_client/features/auth/infrastructure/space_database_opener.dart';

/// Bases dans le dossier privé de l'app (« support », exclu des documents de
/// l'utilisateur).
SpaceDatabaseOpener platformSpaceDatabaseOpener(Clock clock) =>
    _AppSupportOpener(clock);

final class _AppSupportOpener implements SpaceDatabaseOpener {
  const new(this._clock);

  final Clock _clock;

  @override
  Future<Result<SpaceDatabase, SpaceFailure>> open(AccountSpace space) async {
    final root = await _appSupport();
    if (root == null) return const Err(SpaceFailure.storage);
    return await NativeSpaceDatabaseOpener(
      root: root,
      clock: _clock,
    ).open(space);
  }
}

/// Fichiers des espaces, dans le même dossier privé.
SpaceFiles platformSpaceFiles() => const _AppSupportFiles();

final class _AppSupportFiles implements SpaceFiles {
  const new();

  @override
  Future<List<StoredSpace>> list() async {
    final root = await _appSupport();
    return root == null ? const [] : await NativeSpaceFiles(root).list();
  }

  @override
  Future<int?> sizeOf(SpaceId id) async {
    final root = await _appSupport();
    return root == null ? null : await NativeSpaceFiles(root).sizeOf(id);
  }

  @override
  Future<Result<SpaceId, SpaceFailure>> delete(SpaceId id) async {
    final root = await _appSupport();
    if (root == null) return const Err(SpaceFailure.storage);
    return await NativeSpaceFiles(root).delete(id);
  }
}

Future<Directory?> _appSupport() async {
  try {
    return await getApplicationSupportDirectory();
  } on Exception {
    return null;
  }
}
