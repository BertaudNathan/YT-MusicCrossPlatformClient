/// Genre d'une page du catalogue gardée sur l'appareil.
enum CatalogPageKind { album, artist, playlist }

/// Une page : son genre, son identifiant et la langue de ses libellés.
typedef KeptPageKey = ({CatalogPageKind kind, String id, String languageCode});

/// Page gardée, au format du contrat d'API, et heure où le serveur l'a
/// donnée.
typedef KeptPage = ({String body, DateTime fetchedAt});

/// Dernières pages album, artiste et playlist ouvertes, gardées pour les
/// rouvrir tout de suite, même sans réseau (US-LIBRARY-05). Leur fraîcheur
/// est la règle de l'infrastructure qui les demande au serveur.
abstract interface class KeptCatalogPages {
  /// Page gardée pour [key], fraîche ou non ; `null` s'il n'y en a pas.
  Future<KeptPage?> find(KeptPageKey key);

  /// Garde [page] pour [key], ouverte à [openedAt], et oublie les pages
  /// ouvertes avant les [limit] dernières.
  Future<void> keep(
    KeptPageKey key,
    KeptPage page, {
    required DateTime openedAt,
    required int limit,
  });
}
