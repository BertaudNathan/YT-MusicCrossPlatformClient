import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/ui/components/artwork_images.dart';
import 'package:ytmusic_client/features/auth/presentation/artwork_cache_providers.dart';
import 'package:ytmusic_client/features/downloads/domain/download_store.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';

/// Adresses des images gardées avec les téléchargements.
final StreamProvider<Set<Uri>> _keptImagesProvider = StreamProvider<Set<Uri>>(
  (ref) => ref.watch(downloadArtworksProvider)?.watch() ?? Stream.value({}),
);

/// Pochettes de l'app : celles des titres téléchargés d'abord, qui
/// survivent à la déconnexion et au vidage du cache, puis celles du cache.
final artworkImageOfProvider = Provider<ArtworkImageOf>((ref) {
  final cached = ref.watch(artworkCacheProvider).imageOf;
  final artworks = ref.watch(downloadArtworksProvider);
  final kept = ref.watch(_keptImagesProvider);
  final uris = kept.isLoading ? null : kept.value;
  if (artworks == null || uris == null || uris.isEmpty) return cached;
  return (uri) =>
      uris.contains(uri) ? DownloadedArtwork(artworks, uri) : cached(uri);
});

/// Image d'un titre téléchargé, lue dans l'espace chiffré du compte.
@immutable
final class DownloadedArtwork extends ImageProvider<DownloadedArtwork> {
  const new(this._artworks, this._uri);

  final DownloadArtworks _artworks;
  final Uri _uri;

  @override
  Future<DownloadedArtwork> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    DownloadedArtwork key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(codec: key._decode(decode), scale: 1);

  Future<ui.Codec> _decode(ImageDecoderCallback decode) async {
    final bytes = await _artworks.imageOf(_uri) ?? Uint8List(0);
    return await decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is DownloadedArtwork &&
      other._uri == _uri &&
      other._artworks == _artworks;

  @override
  int get hashCode => Object.hash(_uri, _artworks);
}
