import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/artwork_cache.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/artwork_cache_guard.dart';

import '../application/auth_fakes.dart';

final class _FakeArtworkCache implements ArtworkCache {
  int cleared = 0;

  @override
  ImageProvider imageOf(Uri uri) => NetworkImage('$uri');

  @override
  Future<Uint8List?> bytesOf(Uri uri) async => null;

  /// Vidages qui échouent avant le premier réussi.
  int failures = 0;

  @override
  Future<void> clear() async {
    if (failures > 0) {
      failures--;
      throw StateError('index locked');
    }
    cleared++;
  }
}

/// Nombre de vidages après chacun des [states], dans l'ordre.
Future<List<int>> _clearedAfter(List<AuthState> states) async {
  final cache = _FakeArtworkCache();
  final guard = ArtworkCacheGuard(cache);
  return [
    for (final state in states)
      await guard.follow(state).then((_) => cache.cleared),
  ];
}

void main() {
  final first = Authenticated(testAccount);
  final second = Authenticated(otherAccount);

  test('should keep the pictures across a restart of the app', () async {
    expect(await _clearedAfter([const Unknown(), first]), [0, 0]);
  });

  test('should keep the pictures when the session expires', () async {
    expect(await _clearedAfter([first, SessionExpired(testAccount), first]), [
      0,
      0,
      0,
    ]);
  });

  test('should forget the pictures once signed out', () async {
    expect(await _clearedAfter([first, const Unauthenticated()]), [0, 1]);
  });

  test('should forget the pictures of the previous account', () async {
    expect(await _clearedAfter([first, SessionExpired(testAccount), second]), [
      0,
      0,
      1,
    ]);
  });

  test('should forget pictures left by an account signed out before', () async {
    // Relance sans compte connecté : un vidage interrompu est refait.
    expect(await _clearedAfter([const Unknown(), const Unauthenticated()]), [
      0,
      1,
    ]);
  });

  test('should retry a failed clear at the next sign-in', () async {
    final cache = _FakeArtworkCache()..failures = 1;
    final guard = ArtworkCacheGuard(cache);
    await guard.follow(first);

    await guard.follow(const Unauthenticated());
    expect(cache.cleared, 0, reason: 'the clear failed');
    await guard.follow(second);

    expect(cache.cleared, 1);
  });
}
