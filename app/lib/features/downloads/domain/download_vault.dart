import 'dart:typed_data';

import 'package:ytmusic_client/features/downloads/domain/download_id.dart';

/// Audio téléchargé, déchiffré au fil de la lecture.
abstract interface class DownloadedAudio {
  /// Octets d'audio.
  int get length;

  /// Type MIME.
  String get contentType;

  /// Octets de [start] compris à [end] exclu ; le flux finit en erreur si le
  /// fichier a été modifié.
  Stream<Uint8List> read(int start, int end);
}

/// Fichiers audio chiffrés de l'espace d'un compte (offline.md).
abstract interface class DownloadVault {
  /// Chiffre le fichier reçu à [path], puis l'efface dans tous les cas. Faux
  /// si ce n'est pas de l'audio ou si l'écriture a échoué.
  Future<bool> seal(DownloadId id, String path);

  /// Audio du titre, ou `null` s'il manque ou s'il a été modifié ;
  /// [onCorrupted] signale une modification découverte plus loin, pendant la
  /// lecture.
  Future<DownloadedAudio?> open(
    DownloadId id, {
    required void Function() onCorrupted,
  });

  /// Octets occupés par chacun de ces titres ; ceux sans audio n'y sont pas.
  Future<Map<DownloadId, int>> sizesOf(Iterable<DownloadId> ids);

  /// Efface l'audio de ces titres.
  Future<void> delete(Iterable<DownloadId> ids);
}
