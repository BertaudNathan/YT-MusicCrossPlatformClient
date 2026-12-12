import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/search/application/open_catalog_pages.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/catalog_pages.dart';
import 'package:ytmusic_client/features/search/domain/kept_catalog_pages.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/infrastructure/drift_kept_catalog_pages.dart';
import 'package:ytmusic_client/features/search/infrastructure/http_catalog_pages.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_kept_catalog_pages.dart';

/// Page demandée et langue de ses libellés.
typedef CatalogPageKey = ({CatalogId id, String languageCode});

/// Dernières pages ouvertes : dans la base chiffrée de l'espace du compte,
/// ou en mémoire le temps de la session sans espace (web).
final keptCatalogPagesProvider = Provider<KeptCatalogPages>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? MemoryKeptCatalogPages() : DriftKeptCatalogPages(db);
});

/// Pages du catalogue, demandées avec le client HTTP authentifié.
final catalogPagesProvider = Provider<CatalogPages>(
  (ref) => HttpCatalogPages(
    ref.watch(authenticatedApiClientProvider),
    ref.watch(keptCatalogPagesProvider),
    ref.watch(clockProvider),
  ),
);

/// Album ouvert : la page gardée, puis celle du serveur si elle a changé.
final StreamProviderFamily<Result<AlbumDetails, SearchFailure>, CatalogPageKey>
albumDetailsProvider = StreamProvider.autoDispose
    .family<Result<AlbumDetails, SearchFailure>, CatalogPageKey>(
      (ref, key) => OpenAlbum(ref.watch(catalogPagesProvider))(
        key.id,
        languageCode: key.languageCode,
      ),
    );

/// Artiste ouvert : la page gardée, puis celle du serveur si elle a changé.
final StreamProviderFamily<Result<ArtistDetails, SearchFailure>, CatalogPageKey>
artistDetailsProvider = StreamProvider.autoDispose
    .family<Result<ArtistDetails, SearchFailure>, CatalogPageKey>(
      (ref, key) => OpenArtist(ref.watch(catalogPagesProvider))(
        key.id,
        languageCode: key.languageCode,
      ),
    );
