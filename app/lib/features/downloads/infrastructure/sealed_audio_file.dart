import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

// Audio téléchargé, chiffré en AES-256-GCM (offline.md, ADR 0028).
//
// En-tête de 24 octets : « YTMA », version (4 octets), sel aléatoire (12),
// longueur de l'audio (4) ; puis des blocs de 64 Kio, chacun suivi de son tag
// de 16 octets. Chaque fichier a sa propre clé, dérivée (HKDF) de celle de
// l'espace, du sel et du titre ; le numéro du bloc sert donc de nonce sans
// jamais se répéter. L'en-tête est authentifié avec chaque bloc : couper,
// permuter ou renommer un fichier se remarque.

const List<int> _magic = [0x59, 0x54, 0x4D, 0x41, 0, 0, 0, 1];
const _saltLength = 12;
const _tagLength = 16;
final AesGcm _cipher = AesGcm.with256bits();

/// Le fichier n'est pas celui qui a été chiffré, ou n'est pas de l'audio.
final class CorruptedAudioException implements Exception {
  const new();
}

/// Chiffre l'audio [plain] dans [sealed], avec la clé [key] de l'espace ;
/// [context] lie le fichier à son titre. Écrit à côté puis renomme : un
/// chiffrement interrompu ne laisse pas de fichier à moitié écrit. Lève
/// [CorruptedAudioException] si [plain] n'est pas de l'audio.
Future<void> sealAudioFile({
  required File plain,
  required File sealed,
  required List<int> key,
  required String context,
}) async {
  final input = await plain.open();
  final partial = File('${sealed.path}.partial');
  try {
    final header = _newHeader(await input.length());
    final fileKey = await _fileKey(key, header, context);
    final output = await partial.open(mode: FileMode.write);
    try {
      await output.writeFrom(header);
      await _sealBlocks(input, output, fileKey, header);
      await output.flush();
    } finally {
      await output.close();
    }
    await partial.rename(sealed.path);
  } finally {
    await input.close();
    if (partial.existsSync()) await partial.delete();
  }
}

Uint8List _newHeader(int length) {
  final random = Random.secure();
  final header = Uint8List(SealedAudioFile.headerSize)..setAll(0, _magic);
  for (var i = 0; i < _saltLength; i++) {
    header[_magic.length + i] = random.nextInt(256);
  }
  ByteData.sublistView(header).setUint32(_magic.length + _saltLength, length);
  return header;
}

Future<void> _sealBlocks(
  RandomAccessFile input,
  RandomAccessFile output,
  SecretKey key,
  Uint8List header,
) async {
  for (var index = 0; ; index++) {
    final block = await input.read(SealedAudioFile.blockSize);
    if (index == 0 && _contentTypeOf(block) == null) {
      throw const CorruptedAudioException();
    }
    if (block.isEmpty) return;
    final box = await _cipher.encrypt(
      block,
      secretKey: key,
      nonce: _nonce(index),
      aad: header,
    );
    await output.writeFrom(box.cipherText);
    await output.writeFrom(box.mac.bytes);
  }
}

/// Audio chiffré, lu par morceaux sans jamais repasser en clair sur le
/// disque.
final class SealedAudioFile {
  const new _(
    this._file,
    this._key,
    this._header, {
    required this.length,
    required this.contentType,
  });

  /// Taille d'un bloc d'audio.
  static const int blockSize = 64 * 1024;

  /// Taille de l'en-tête.
  static const int headerSize = 24;

  /// Ouvre [file] et vérifie son premier bloc ; lève
  /// [CorruptedAudioException] s'il ne correspond pas à [key] et [context],
  /// ou s'il a été modifié.
  static Future<SealedAudioFile> open(
    File file, {
    required List<int> key,
    required String context,
  }) async {
    final header = await _headerOf(file);
    final length = ByteData.sublistView(header)
        .getUint32(_magic.length + _saltLength);
    final fileKey = await _fileKey(key, header, context);
    final probe = SealedAudioFile._(
      file,
      fileKey,
      header,
      length: length,
      contentType: '',
    );
    final input = await file.open();
    try {
      final type = _contentTypeOf(await probe._block(input, 0));
      if (type == null) throw const CorruptedAudioException();
      return SealedAudioFile._(
        file,
        fileKey,
        header,
        length: length,
        contentType: type,
      );
    } finally {
      await input.close();
    }
  }

  static Future<Uint8List> _headerOf(File file) async {
    final input = await file.open();
    try {
      final header = await input.read(headerSize);
      final known =
          header.length == headerSize &&
          [for (var i = 0; i < _magic.length; i++) header[i] == _magic[i]]
              .every((same) => same);
      if (!known) throw const CorruptedAudioException();
      return header;
    } finally {
      await input.close();
    }
  }

  final File _file;
  final SecretKey _key;
  final Uint8List _header;

  /// Octets d'audio, une fois déchiffrés.
  final int length;

  /// `audio/webm` ou `audio/mp4`, d'après les premiers octets.
  final String contentType;

  /// Audio de l'octet [start] compris à [end] exclu. Lève
  /// [CorruptedAudioException] sur un bloc modifié.
  Stream<Uint8List> read(int start, int end) async* {
    final input = await _file.open();
    try {
      for (var at = start; at < end;) {
        final index = at ~/ blockSize;
        final from = at - index * blockSize;
        final block = await _block(input, index);
        final to = min(block.length, end - index * blockSize);
        if (to <= from) throw const CorruptedAudioException();
        yield Uint8List.sublistView(block, from, to);
        at = index * blockSize + to;
      }
    } finally {
      await input.close();
    }
  }

  Future<Uint8List> _block(RandomAccessFile input, int index) async {
    final size = min(blockSize, length - index * blockSize);
    if (size <= 0) throw const CorruptedAudioException();
    await input.setPosition(headerSize + index * (blockSize + _tagLength));
    final stored = await input.read(size + _tagLength);
    if (stored.length < size + _tagLength) {
      throw const CorruptedAudioException();
    }
    final box = SecretBox(
      Uint8List.sublistView(stored, 0, size),
      nonce: _nonce(index),
      mac: Mac(Uint8List.sublistView(stored, size)),
    );
    try {
      return Uint8List.fromList(
        await _cipher.decrypt(box, secretKey: _key, aad: _header),
      );
    } on SecretBoxAuthenticationError {
      throw const CorruptedAudioException();
    }
  }
}

Future<SecretKey> _fileKey(List<int> key, Uint8List header, String context) =>
    Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
      secretKey: SecretKey(key),
      nonce: Uint8List.sublistView(
        header,
        _magic.length,
        _magic.length + _saltLength,
      ),
      info: utf8.encode('ytmusic download audio v1 $context'),
    );

Uint8List _nonce(int index) {
  final nonce = Uint8List(12);
  ByteData.sublistView(nonce).setUint32(8, index);
  return nonce;
}

/// Type de l'audio d'après ses premiers octets, ou `null`.
String? _contentTypeOf(Uint8List start) {
  bool has(int at, List<int> bytes) =>
      start.length >= at + bytes.length &&
      [for (var i = 0; i < bytes.length; i++) start[at + i] == bytes[i]]
          .every((same) => same);
  if (has(0, const [0x1A, 0x45, 0xDF, 0xA3])) return 'audio/webm';
  if (has(4, ascii.encode('ftyp'))) return 'audio/mp4';
  return null;
}
