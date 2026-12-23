import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Photo prête à recadrer : redressée, réduite, en JPEG.
typedef PreparedImage = ({Uint8List bytes, int width, int height});

/// Carré à garder, en pixels de l'image préparée.
typedef SquareCrop = ({int left, int top, int side});

/// Recadre une photo en carré, comme YouTube veut l'image d'une playlist
/// (ADR 0022). Le travail se fait hors du fil de l'interface quand la
/// plateforme le permet. L'image rendue est un JPEG neuf, sans aucune
/// métadonnée (lieu, date, appareil).
interface class SquareImageCropper {
  const new({this.maxPreparedSide = 2048, this.maxSide = 1200});

  /// Plus grand côté de la photo montrée pour le recadrage.
  final int maxPreparedSide;

  /// Côté de l'image rendue, au plus.
  final int maxSide;

  /// La photo [picked], redressée selon son orientation et réduite ; `null`
  /// si elle ne se lit pas.
  Future<PreparedImage?> prepare(Uint8List picked) =>
      compute(_prepare, (picked, maxPreparedSide));

  /// Le carré [crop] de [image], réduit à [maxSide] ; `null` s'il échoue.
  Future<Uint8List?> crop(PreparedImage image, SquareCrop crop) =>
      compute(_crop, (image.bytes, crop, maxSide));
}

PreparedImage? _prepare((Uint8List, int) job) {
  final (bytes, maxSide) = job;
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  var upright = img.bakeOrientation(decoded);
  if (max(upright.width, upright.height) > maxSide) {
    final wide = upright.width >= upright.height;
    upright = img.copyResize(
      upright,
      width: wide ? maxSide : null,
      height: wide ? null : maxSide,
      interpolation: img.Interpolation.average,
    );
  }
  upright.exif = img.ExifData();
  return (
    bytes: img.encodeJpg(upright, quality: 92),
    width: upright.width,
    height: upright.height,
  );
}

Uint8List? _crop((Uint8List, SquareCrop, int) job) {
  final (bytes, crop, maxSide) = job;
  final decoded = img.decodeJpg(bytes);
  if (decoded == null) return null;
  final side = min(crop.side, min(decoded.width, decoded.height));
  final left = crop.left.clamp(0, decoded.width - side);
  final top = crop.top.clamp(0, decoded.height - side);
  var square = img.copyCrop(
    decoded,
    x: left,
    y: top,
    width: side,
    height: side,
  );
  if (side > maxSide) {
    square = img.copyResize(
      square,
      width: maxSide,
      height: maxSide,
      interpolation: img.Interpolation.average,
    );
  }
  square.exif = img.ExifData();
  return img.encodeJpg(square, quality: 85);
}
