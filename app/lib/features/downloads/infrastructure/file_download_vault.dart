import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/domain/download_vault.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/sealed_audio_file.dart';

/// Audio chiffré dans le dossier `downloads` de l'espace du compte : effacé et
/// compté avec lui (ADR 0006, 0028). La clé est celle de l'espace, dont celle
/// de chaque fichier est dérivée.
final class FileDownloadVault implements DownloadVault {
  const new(this._folder, {required this._key});

  final Directory _folder;
  final List<int> _key;

  File _fileOf(DownloadId id) => File('${_folder.path}/${id.fileName}');

  @override
  Future<bool> seal(DownloadId id, String path) async {
    final plain = File(path);
    try {
      await _folder.create(recursive: true);
      await _seal(path, _fileOf(id).path, _key, id.value);
      return true;
    } on Exception {
      return false;
    } finally {
      await _erase(plain);
    }
  }

  // Dans un isolat à part : chiffrer un titre prend trop longtemps pour une
  // image. Statique : rien d'autre que ces valeurs n'y est copié.
  static Future<void> _seal(
    String plain,
    String sealed,
    List<int> key,
    String context,
  ) => Isolate.run(
    () => sealAudioFile(
      plain: File(plain),
      sealed: File(sealed),
      key: key,
      context: context,
    ),
  );

  @override
  Future<DownloadedAudio?> open(
    DownloadId id, {
    required void Function() onCorrupted,
  }) async {
    try {
      final file = await SealedAudioFile.open(
        _fileOf(id),
        key: _key,
        context: id.value,
      );
      return _VaultAudio(
        length: file.length,
        contentType: file.contentType,
        readPart: (start, end) =>
            _readPart(_fileOf(id).path, _key, id.value, (start, end)),
        onCorrupted: onCorrupted,
      );
    } on Exception {
      return null;
    }
  }

  // Dans un isolat aussi : le lecteur demande souvent le titre entier d'un
  // coup, et le déchiffrer figerait l'interface.
  static Future<Uint8List> _readPart(
    String sealed,
    List<int> key,
    String context,
    (int, int) range,
  ) => Isolate.run(() async {
    final file = await SealedAudioFile.open(
      File(sealed),
      key: key,
      context: context,
    );
    final part = BytesBuilder(copy: false);
    await file.read(range.$1, range.$2).forEach(part.add);
    return part.takeBytes();
  });

  @override
  Future<Map<DownloadId, int>> sizesOf(Iterable<DownloadId> ids) =>
      _measure({for (final id in ids) id: _fileOf(id).path});

  // Dans un isolat : des milliers de fichiers figeraient l'interface.
  static Future<Map<DownloadId, int>> _measure(Map<DownloadId, String> paths) =>
      Isolate.run(() {
        final sizes = <DownloadId, int>{};
        for (final MapEntry(key: id, value: path) in paths.entries) {
          final file = FileStat.statSync(path);
          if (file.type == FileSystemEntityType.file) sizes[id] = file.size;
        }
        return sizes;
      });

  @override
  Future<void> delete(Iterable<DownloadId> ids) async {
    for (final id in ids) {
      await _erase(_fileOf(id));
    }
  }

  static Future<void> _erase(File file) async {
    try {
      if (file.existsSync()) await file.delete();
    } on FileSystemException {
      // En cours de lecture (Windows) : effacé avec l'espace, ou remplacé au
      // prochain téléchargement.
    }
  }
}

final class _VaultAudio implements DownloadedAudio {
  const new({
    required this.length,
    required this.contentType,
    required this._readPart,
    required this._onCorrupted,
  });

  /// Audio déchiffré à la fois : assez pour ne pas créer trop d'isolats, assez
  /// peu pour que la lecture commence aussitôt.
  static const int _partSize = 8 * SealedAudioFile.blockSize;

  final Future<Uint8List> Function(int start, int end) _readPart;
  final void Function() _onCorrupted;

  @override
  final int length;

  @override
  final String contentType;

  @override
  Stream<Uint8List> read(int start, int end) async* {
    try {
      for (var at = start; at < end;) {
        // Jusqu'à une frontière de blocs : aucun n'est déchiffré deux fois.
        final to = min(end, (at ~/ _partSize + 1) * _partSize);
        yield await _readPart(at, to);
        at = to;
      }
    } on Exception {
      _onCorrupted();
      rethrow;
    }
  }
}
