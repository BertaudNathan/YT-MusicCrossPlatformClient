import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Pochettes affichées par l'app (offline.md : cache disque persistant) :
/// une pochette déjà vue reste visible sans réseau, app relancée comprise.
abstract interface class ArtworkCache {
  /// Image de la pochette [uri], déjà validée (`ArtworkUrl`).
  ImageProvider imageOf(Uri uri);

  /// Fichier de la pochette [uri], pour le garder ailleurs, ou `null` si elle
  /// n'est ni gardée ni joignable.
  Future<Uint8List?> bytesOf(Uri uri);

  /// Oublie toutes les pochettes gardées : elles disent ce qui a été vu.
  Future<void> clear();
}

/// Pochettes téléchargées à chaque fois, rien n'est gardé sur l'appareil :
/// le web, où le navigateur a son propre cache, et les tests.
final class NetworkArtwork implements ArtworkCache {
  const new();

  @override
  ImageProvider imageOf(Uri uri) => NetworkImage('$uri');

  @override
  Future<Uint8List?> bytesOf(Uri uri) async => null;

  @override
  Future<void> clear() async {}
}

/// Pochettes gardées dans le dossier de cache de l'app, hors de toute
/// sauvegarde : servies d'abord depuis le disque, puis rafraîchies quand le
/// serveur d'images les dit périmées. Sans réseau, la copie gardée reste
/// affichée, même périmée.
final class DiskArtworkCache implements ArtworkCache {
  /// [fileService] et [repository] : téléchargement et index, remplacés en
  /// test.
  new({FileService? fileService, CacheInfoRepository? repository})
    : _manager = CacheManager(
        Config(
          _key,
          // Une pochette non revue depuis tout ce temps est oubliée.
          stalePeriod: const Duration(days: 60),
          // Environ 100 Mo : les plus anciennement vues partent d'abord.
          maxNrOfCacheObjects: 600,
          fileService: fileService ?? HttpFileService(),
          repo: repository ?? _index(),
        ),
      );

  static const _key = 'artwork';

  final CacheManager _manager;

  /// Index du cache, comme le choisit `flutter_cache_manager` par défaut.
  static CacheInfoRepository _index() =>
      Platform.isAndroid || Platform.isIOS || Platform.isMacOS
      ? CacheObjectProvider(databaseName: _key)
      : JsonCacheInfoRepository(databaseName: _key);

  @override
  ImageProvider imageOf(Uri uri) =>
      CachedNetworkImageProvider('$uri', cacheManager: _manager);

  @override
  Future<Uint8List?> bytesOf(Uri uri) async {
    try {
      final file = await _manager.getSingleFile('$uri');
      return await file.readAsBytes();
    } on Exception {
      return null;
    }
  }

  /// Lève si une pochette ou l'index n'ont pas pu être effacés : ce qui
  /// reste l'est au vidage suivant.
  @override
  Future<void> clear() => _manager.emptyCache();
}
