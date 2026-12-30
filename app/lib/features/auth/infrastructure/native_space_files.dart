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
  Future<List<StoredSpace>> list() async {
    final folder = Directory('${_root.path}/spaces');
    try {
      if (!folder.existsSync()) return const [];
      return [
        await for (final entity in folder.list(followLinks: false))
          if (entity is Directory) ?_read(entity),
      ];
    } on FileSystemException {
      return const [];
    }
  }

  /// Chaque ouverture écrit dans la base : sa date est celle de la dernière
  /// utilisation. Sans base, celle du dossier.
  static StoredSpace? _read(Directory folder) {
    final name = folder.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
    final id = SpaceId.create(name).fold<SpaceId?>((id) => id, (_) => null);
    if (id == null) return null;
    final base = File('${folder.path}/space.sqlite');
    final stat = base.existsSync() ? base.statSync() : folder.statSync();
    return (id: id, lastUsedAt: stat.modified);
  }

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
