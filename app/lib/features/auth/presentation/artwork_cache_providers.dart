import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/infrastructure/artwork_cache.dart';
import 'package:ytmusic_client/features/auth/presentation/artwork_cache_guard.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';

/// Pochettes de l'app : gardées sur le disque, sauf sur le web et en test,
/// où `main.dart` ne remplace pas ce choix.
final artworkCacheProvider = Provider<ArtworkCache>(
  (ref) => const NetworkArtwork(),
);

/// Vide les pochettes à la déconnexion et au changement de compte ; à garder
/// écouté par la racine de l'app.
final artworkCacheGuardProvider = Provider<ArtworkCacheGuard>((ref) {
  final guard = ArtworkCacheGuard(ref.watch(artworkCacheProvider));
  ref.listen(
    authStateProvider,
    (_, state) => unawaited(guard.follow(state)),
    fireImmediately: true,
  );
  return guard;
});
