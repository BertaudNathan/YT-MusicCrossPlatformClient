import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/image_metadata.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';

/// Image d'une playlist, vérifiée avant l'envoi comme YouTube la veut
/// (`playlistImages.insert`) : PNG ou JPEG, carrée à 5 % près. La
/// documentation annonce 2 Mo ou 50 Mo selon les pages : la limite la plus
/// basse vaut ici. Ses métadonnées (EXIF : lieu, date, appareil) sont
/// retirées : elles ne quittent pas l'appareil.
@immutable
final class PlaylistImage {
  const new _(this.bytes, this.mimeType);

  static const int maxBytes = 2 * 1024 * 1024;

  static Result<PlaylistImage, PlaylistFieldFailure> create(Uint8List picked) {
    final bytes = withoutMetadata(picked);
    if (bytes.length > maxBytes) {
      return const Err(PlaylistFieldFailure.imageTooLarge);
    }
    final (mimeType, size) = _isPng(bytes)
        ? ('image/png', _pngSize(bytes))
        : ('image/jpeg', _jpegSize(bytes));
    if (size == null) return const Err(PlaylistFieldFailure.imageFormat);
    if (!_isSquare(size)) return const Err(PlaylistFieldFailure.imageNotSquare);
    return Success(PlaylistImage._(bytes, mimeType));
  }

  final Uint8List bytes;

  /// `image/png` ou `image/jpeg`.
  final String mimeType;
}

typedef _Size = ({int width, int height});

const _pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

bool _isPng(Uint8List bytes) =>
    bytes.length >= _pngSignature.length &&
    Iterable<int>.generate(_pngSignature.length)
        .every((i) => bytes[i] == _pngSignature[i]);

int _uint16(Uint8List bytes, int at) => bytes[at] << 8 | bytes[at + 1];

int _uint32(Uint8List bytes, int at) =>
    _uint16(bytes, at) << 16 | _uint16(bytes, at + 2);

// Largeur et hauteur suivent la signature, dans le bloc IHDR.
_Size? _pngSize(Uint8List bytes) => bytes.length < 24
    ? null
    : (width: _uint32(bytes, 16), height: _uint32(bytes, 20));

// Parcourt les segments jusqu'au premier « début d'image » (SOF), qui porte
// la hauteur puis la largeur.
_Size? _jpegSize(Uint8List bytes) {
  if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return null;
  var at = 2;
  while (at + 9 <= bytes.length) {
    if (bytes[at] != 0xFF) return null;
    final marker = bytes[at + 1];
    if (_isFrameStart(marker)) {
      return (width: _uint16(bytes, at + 7), height: _uint16(bytes, at + 5));
    }
    at += 2 + _uint16(bytes, at + 2);
  }
  return null;
}

// SOF0 à SOF15, sauf les tables de Huffman (C4), JPG (C8) et DAC (CC).
bool _isFrameStart(int marker) =>
    marker >= 0xC0 &&
    marker <= 0xCF &&
    marker != 0xC4 &&
    marker != 0xC8 &&
    marker != 0xCC;

bool _isSquare(_Size size) {
  final longest = size.width > size.height ? size.width : size.height;
  if (longest == 0) return false;
  return (size.width - size.height).abs() <= longest * 0.05;
}
