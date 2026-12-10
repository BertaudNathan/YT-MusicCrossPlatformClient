import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';

/// Session dans le stockage sécurisé de la plateforme (Keychain, Keystore,
/// DPAPI sous Windows), jamais dans `shared_preferences` (securite.md, A02).
///
/// Une valeur illisible est ignorée : l'utilisateur se reconnecte.
final class SecureSessionStore implements SessionStore {
  const new(this._storage);

  final FlutterSecureStorage _storage;

  // Version dans la clé : un changement de format n'essaie pas de relire
  // l'ancien.
  static const _key = 'auth.session.v1';

  @override
  Future<StoredSession?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      return raw == null ? null : _decode(jsonDecode(raw));
    } on Exception {
      return null;
    }
  }

  @override
  Future<Result<void, SignInFailure>> save(StoredSession session) async {
    try {
      await _storage.write(key: _key, value: jsonEncode(_encode(session)));
      return const Success(null);
    } on Exception {
      return const Err(SignInFailure.storage);
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } on Exception {
      // Rien à faire : une session illisible est de toute façon ignorée.
    }
  }

  Map<String, Object?> _encode(StoredSession session) => {
    'channelId': session.account.id.value,
    'name': session.account.name.value,
    'accessToken': session.tokens.accessToken,
    'refreshToken': session.tokens.refreshToken,
    'expiresAt': session.tokens.expiresAt.toIso8601String(),
  };

  StoredSession? _decode(Object? json) {
    if (json case {
      'channelId': final String channelId,
      'name': final String name,
      'accessToken': final String accessToken,
      'refreshToken': final String? refreshToken,
      'expiresAt': final String expiresAt,
    }) {
      final id = AccountId.create(channelId).fold((v) => v, (_) => null);
      final accountName = AccountName.create(name).fold((v) => v, (_) => null);
      final expiry = DateTime.tryParse(expiresAt);
      if (id == null || accountName == null || expiry == null) return null;
      return SessionTokens.restore(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresAt: expiry,
      ).fold(
        (tokens) => StoredSession(
          account: Account(id: id, name: accountName),
          tokens: tokens,
        ),
        (_) => null,
      );
    }
    return null;
  }
}
