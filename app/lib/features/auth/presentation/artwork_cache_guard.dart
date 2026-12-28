import 'package:ytmusic_client/core/infrastructure/artwork_cache.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';

/// Vide le cache des pochettes quand elles pourraient se montrer à un autre
/// compte (US-AUTH-07) : à la déconnexion et au changement de compte. Une
/// relance de l'app ou une session expirée les gardent : elles restent
/// visibles hors-ligne.
final class ArtworkCacheGuard {
  new(this._cache);

  final ArtworkCache _cache;
  AccountId? _owner;

  /// Un vidage a échoué : il est refait au prochain état suivi.
  bool _pending = false;

  /// Suit le nouvel état de connexion [state].
  Future<void> follow(AuthState state) async {
    final account = switch (state) {
      Authenticated(:final account) ||
      SessionExpired(:final account) => account.id,
      Unauthenticated() => null,
      // Session en cours de relecture : rien n'est encore connu.
      Unknown() => _owner,
    };
    final changed =
        state is Unauthenticated || (_owner != null && account != _owner);
    _owner = account;
    if (changed || _pending) await _clear();
  }

  // Ne lève jamais : la garde est suivie sans être attendue.
  Future<void> _clear() async {
    try {
      await _cache.clear();
      _pending = false;
    } on Object {
      _pending = true;
    }
  }
}
