import 'dart:typed_data';

import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';

T _valid<T>(Result<T, Failure> result) =>
    result.fold((value) => value, (_) => throw StateError('valid sample'));

/// PNG carré de [side] × [side], réduit à sa signature et à son en-tête.
Uint8List samplePngOf(int side) => Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
  0, 0, 0, 13, 0x49, 0x48, 0x44, 0x52, 0, 0, 0, side, 0, 0, 0, side, //
  8, 6, 0, 0, 0, 0, 0, 0, 0,
]);

/// PNG carré de 1 × 1.
final Uint8List samplePng = samplePngOf(1);

/// Image de playlist valide, de [side] pixels de côté.
PlaylistImage sampleImage({int side = 1}) =>
    _valid(PlaylistImage.create(samplePngOf(side)));

/// Playlist à créer, avec une image si [withImage].
PlaylistDraft sampleDraft({bool withImage = false}) => PlaylistDraft(
  title: _valid(PlaylistTitle.create('Road trip')),
  description: _valid(PlaylistDescription.create('For the car')),
  visibility: PlaylistVisibility.unlisted,
  image: withImage ? sampleImage() : null,
);
