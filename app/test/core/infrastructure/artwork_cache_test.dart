import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:ytmusic_client/core/infrastructure/artwork_cache.dart';

final Uri _cover = Uri.parse('https://i.ytimg.com/vi/x/hq.jpg');

/// Image PNG transparente de 1 × 1 pixel.
final List<int> _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
  'WjR9awAAAABJRU5ErkJggg==',
);

/// Dossiers de l'app dans [root], gardés d'une « relance » à l'autre.
final class _Folders extends PathProviderPlatform {
  new(this.root);

  final String root;

  @override
  Future<String?> getTemporaryPath() async => root;

  @override
  Future<String?> getApplicationSupportPath() async => root;
}

final class _Picture implements FileServiceResponse {
  new({required this.fresh});

  /// Encore valable d'après le serveur d'images.
  final bool fresh;

  @override
  Stream<List<int>> get content => Stream.value(_png);

  @override
  int? get contentLength => _png.length;

  @override
  int get statusCode => 200;

  @override
  DateTime get validTill => DateTime.now().add(Duration(days: fresh ? 1 : -1));

  @override
  String? get eTag => null;

  @override
  String get fileExtension => '.png';
}

/// Serveur d'images : répond, ou échoue en mode avion.
final class _ImageServer extends FileService {
  bool online = true;
  bool fresh = true;
  int requests = 0;

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    requests++;
    if (!online) throw const SocketException('offline');
    return _Picture(fresh: fresh);
  }
}

/// Vrai si l'image de [cache] s'affiche.
Future<bool> _shows(ArtworkCache cache) {
  // Comme après une relance : plus rien en mémoire.
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
  final shown = Completer<bool>();
  void answer(bool value) {
    if (!shown.isCompleted) shown.complete(value);
  }

  cache
      .imageOf(_cover)
      .resolve(ImageConfiguration.empty)
      .addListener(
        ImageStreamListener(
          (_, _) => answer(true),
          onError: (_, _) => answer(false),
        ),
      );
  return shown.future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DiskArtworkCache', () {
    late Directory root;
    late Directory folder;
    late _ImageServer server;

    setUpAll(() async {
      root = await Directory.systemTemp.createTemp('artwork_cache_test');
    });

    setUp(() async {
      folder = await root.createTemp();
      PathProviderPlatform.instance = _Folders(folder.path);
      server = _ImageServer();
    });

    // À la fin seulement : le cache crée son dossier sans qu'on l'attende.
    tearDownAll(() async {
      try {
        await root.delete(recursive: true);
      } on FileSystemException {
        // Fichier encore ouvert (Windows) : le système videra le dossier.
      }
    });

    DiskArtworkCache open() => DiskArtworkCache(
      fileService: server,
      repository: JsonCacheInfoRepository.withFile(
        File('${folder.path}/index.json'),
      ),
    );

    test('should show a picture already seen without network', () async {
      expect(await _shows(open()), isTrue);
      server.online = false;

      expect(await _shows(open()), isTrue);
      expect(server.requests, 1);
    });

    test('should show an outdated picture without network', () async {
      server.fresh = false;
      expect(await _shows(open()), isTrue);
      server.online = false;

      expect(await _shows(open()), isTrue);
    });

    test('should show nothing offline for a picture never seen', () async {
      server.online = false;

      expect(await _shows(open()), isFalse);
    });

    test('should forget every picture once cleared', () async {
      final cache = open();
      await _shows(cache);

      await cache.clear();

      server.online = false;
      expect(await _shows(cache), isFalse);
    });
  });

  test('NetworkArtwork should keep nothing on the device', () async {
    const artwork = NetworkArtwork();

    expect(artwork.imageOf(_cover), isA<NetworkImage>());
    await artwork.clear();
  });
}
