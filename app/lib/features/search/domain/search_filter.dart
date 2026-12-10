/// Genre de résultats demandé (US-SEARCH-01), comme `SearchFilter` dans
/// docs/api/openapi.json.
enum SearchFilter {
  all('all'),
  songs('songs'),
  videos('videos'),
  albums('albums'),
  artists('artists'),
  playlists('playlists');

  new(this.apiValue);

  /// Valeur du paramètre `filter` du serveur.
  final String apiValue;
}
