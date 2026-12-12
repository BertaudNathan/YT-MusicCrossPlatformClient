import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/catalog_pages.dart';
import 'package:ytmusic_client/features/search/domain/kept_catalog_pages.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/infrastructure/catalog_failure.dart';
import 'package:ytmusic_client/features/search/infrastructure/catalog_page_mapper.dart';

typedef _Reader<P> = P? Function(Object? body, CatalogId id);

/// Pages par `GET /v1/albums/{albumId}` et `GET /v1/artists/{artistId}`, avec
/// le client HTTP authentifié (US-LIBRARY-05).
///
/// Les [keptPages] dernières pages ouvertes sont gardées : une page gardée
/// s'affiche tout de suite ; passé [freshFor], elle est redemandée et la
/// nouvelle n'est affichée que si elle a changé. Sans réseau, la page gardée
/// reste affichée.
final class HttpCatalogPages implements CatalogPages {
  const new(this._dio, this._kept, this._clock);

  /// Durée pendant laquelle une page gardée n'est pas redemandée.
  static const freshFor = Duration(hours: 1);

  /// Nombre de pages gardées, tous genres confondus.
  static const keptPages = 10;

  final Dio _dio;
  final KeptCatalogPages _kept;
  final Clock _clock;

  @override
  Stream<Result<AlbumDetails, SearchFailure>> album(
    CatalogId id, {
    required String languageCode,
  }) => _page(
    (kind: CatalogPageKind.album, id: id.value, languageCode: languageCode),
    id,
    albumDetailsFrom,
  );

  @override
  Stream<Result<ArtistDetails, SearchFailure>> artist(
    CatalogId id, {
    required String languageCode,
  }) => _page(
    (kind: CatalogPageKind.artist, id: id.value, languageCode: languageCode),
    id,
    artistDetailsFrom,
  );

  Stream<Result<P, SearchFailure>> _page<P extends Object>(
    KeptPageKey key,
    CatalogId id,
    _Reader<P> read,
  ) async* {
    final now = _clock.now();
    final kept = await _kept.find(key);
    final shown = kept == null ? null : _decode(kept.body, id, read);
    if (shown != null) yield Success(shown);
    if (kept != null && shown != null && _isFresh(kept, now)) {
      await _keep(key, kept, now);
      return;
    }
    final fetched = await _fetch(key);
    final newer = _newer(fetched, kept, id, read);
    if (newer case Success(:final value)) {
      await _keep(key, (body: value.body, fetchedAt: now), now);
      if (value.changed || shown == null) yield Success(value.page);
    } else if (newer case Err(:final failure) when shown == null) {
      yield Err(failure);
    }
  }

  bool _isFresh(KeptPage kept, DateTime now) =>
      now.difference(kept.fetchedAt) < freshFor;

  Future<void> _keep(KeptPageKey key, KeptPage page, DateTime now) =>
      _kept.keep(key, page, openedAt: now, limit: keptPages);

  /// Page reçue, lisible, et si elle diffère de celle gardée.
  Result<({String body, P page, bool changed}), SearchFailure>
  _newer<P extends Object>(
    Result<String, SearchFailure> fetched,
    KeptPage? kept,
    CatalogId id,
    _Reader<P> read,
  ) => fetched.fold((body) {
    final page = _decode(body, id, read);
    if (page == null) return const Err(SearchFailure.unexpected);
    return Success((body: body, page: page, changed: body != kept?.body));
  }, Err.new);

  /// Identifiant validé à la frontière (CatalogId) : chemin sans injection.
  Future<Result<String, SearchFailure>> _fetch(KeptPageKey key) async {
    final collection = switch (key.kind) {
      CatalogPageKind.album => '/v1/albums',
      CatalogPageKind.artist => '/v1/artists',
      CatalogPageKind.playlist => '/v1/playlists',
    };
    try {
      final response = await _dio.get<String>(
        '$collection/${key.id}',
        options: Options(
          headers: {'Accept-Language': key.languageCode},
          responseType: ResponseType.plain,
        ),
      );
      return Success(response.data ?? '');
    } on DioException catch (error) {
      return Err(catalogFailureOf(error));
    }
  }

  /// Relue comme une réponse du serveur : un contenu invalide est ignoré.
  static P? _decode<P>(String body, CatalogId id, _Reader<P> read) {
    try {
      return read(jsonDecode(body), id);
    } on FormatException {
      return null;
    }
  }
}
