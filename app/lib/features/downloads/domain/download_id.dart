import 'dart:convert';

import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';

/// Raison pour laquelle un titre ne peut pas être téléchargé.
final class DownloadFailure extends Failure {
  const new _(super.code);

  /// Identifiant de titre mal formé.
  static const invalidTrack = DownloadFailure._('download_invalid_track');
}

/// Identifiant YouTube d'un titre téléchargé, validé : il sert à demander
/// son audio et à nommer son fichier.
@immutable
final class DownloadId {
  const new _(this.value);

  static final _pattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

  /// Valide un identifiant de vidéo YouTube (11 caractères).
  static Result<DownloadId, DownloadFailure> create(String raw) =>
      _pattern.hasMatch(raw)
      ? Success(DownloadId._(raw))
      : const Err(DownloadFailure.invalidTrack);

  /// Identifiant brut.
  final String value;

  /// Nom de fichier du titre, en hexadécimal : deux identifiants qui ne
  /// diffèrent que par la casse donneraient sinon le même fichier sous
  /// Windows et macOS.
  String get fileName => [
    for (final byte in ascii.encode(value))
      byte.toRadixString(16).padLeft(2, '0'),
  ].join();

  @override
  bool operator ==(Object other) => other is DownloadId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'DownloadId($value)';
}
