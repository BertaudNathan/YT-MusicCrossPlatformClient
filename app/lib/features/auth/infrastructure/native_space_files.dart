import 'dart:io';

import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/domain/space_files.dart';

/// Dossier de l'espace [id] sous [root] : `<root>/spaces/<SpaceId>` (ADR 0006).
Directory spaceDirectory(Directory root, SpaceId id) =>
    Directory('${root.path}/spaces/${id.value}');

/// Fichiers des espaces sur les plateformes natives.
final class NativeSpaceFiles implements SpaceFiles {
  const new(this._root);

  final Directory _root;

  @override
  Future<int?> sizeOf(SpaceId id) async {
    final folder = spaceDirectory(_root, id);
    try {
      if (!folder.existsSync()) return 0;
      var total = 0;
      await for (final entity in folder.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is File) total += await entity.length();
      }
      return total;
    } on FileSystemException {
      return 0;
    }
  }

  @override
  Future<Result<SpaceId, SpaceFailure>> delete(SpaceId id) async {
    final folder = spaceDirectory(_root, id);
    try {
      if (folder.existsSync()) await folder.delete(recursive: true);
      return Success(id);
    } on FileSystemException {
      return const Err(SpaceFailure.storage);
    }
  }
}
