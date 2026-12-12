import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/catalog_pages.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';

/// Ouvre la page d'un album (US-LIBRARY-05) : gardée d'abord, puis à jour.
final class OpenAlbum {
  const new(this._pages);

  final CatalogPages _pages;

  Stream<Result<AlbumDetails, SearchFailure>> call(
    CatalogId id, {
    required String languageCode,
  }) => _pages.album(id, languageCode: languageCode);
}

/// Ouvre la page d'un artiste (US-LIBRARY-05) : gardée d'abord, puis à jour.
final class OpenArtist {
  const new(this._pages);

  final CatalogPages _pages;

  Stream<Result<ArtistDetails, SearchFailure>> call(
    CatalogId id, {
    required String languageCode,
  }) => _pages.artist(id, languageCode: languageCode);
}
