import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/session_failure.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';
import 'package:ytmusic_client/features/auth/domain/token_refresher.dart';

typedef _Renewal = Result<StoredSession, SessionFailure>;

/// Tient la session ouverte : fournit le jeton d'accès et le rafraîchit avant
/// son expiration ou après un refus du serveur (US-AUTH-06).
///
/// Un seul rafraîchissement à la fois, partagé par les requêtes simultanées.
/// Hors-ligne, la session reste ouverte ; seul un refus de Google l'expire.
final class SessionKeeper implements AccessTokenSource {
  new({
    required this._store,
    required this._refresher,
    required this._clock,
    required this._onExpired,
  });

  final SessionStore _store;
  final TokenRefresher _refresher;
  final Clock _clock;
  final void Function(Account account) _onExpired;

  StoredSession? _session;
  Future<_Renewal>? _renewal;

  // Incrémenté par [forget] : un rafraîchissement lancé avant ne doit ni
  // réécrire l'ancienne session ni l'expirer (déconnexion, autre compte).
  int _generation = 0;

  @override
  Future<Result<String, SessionFailure>> accessToken() async {
    final session = _session ??= await _store.read();
    if (session == null) return const Err(SessionFailure.expired);
    if (!session.tokens.needsRefreshAt(_clock.now())) {
      return Success(session.tokens.accessToken);
    }
    return _accessTokenOf(await _renew(session));
  }

  @override
  Future<Result<String, SessionFailure>> renewAfterRejection(
    String rejected,
  ) async {
    final session = _session ??= await _store.read();
    if (session == null) return const Err(SessionFailure.expired);
    // Une autre requête a déjà remplacé le jeton refusé.
    if (session.tokens.accessToken != rejected) {
      return Success(session.tokens.accessToken);
    }
    return _accessTokenOf(await _renew(session));
  }

  /// Oublie la session en mémoire : elle sera relue (connexion, déconnexion).
  void forget() {
    _generation++;
    _session = null;
    _renewal = null;
  }

  Future<_Renewal> _renew(StoredSession session) {
    if (_renewal case final pending?) return pending;
    late final Future<_Renewal> renewal;
    renewal = _refresh(session).whenComplete(() {
      if (identical(_renewal, renewal)) _renewal = null;
    });
    return _renewal = renewal;
  }

  Future<_Renewal> _refresh(StoredSession session) async {
    final refreshToken = session.tokens.refreshToken;
    if (refreshToken == null) return _expire(session);
    final generation = _generation;
    final outcome = await _refresher.refresh(refreshToken);
    // Session oubliée pendant le rafraîchissement : résultat périmé.
    if (generation != _generation) return const Err(SessionFailure.expired);
    switch (outcome) {
      case Err(failure: SessionFailure.expired):
        return _expire(session);
      case Err(:final failure):
        return Err(failure);
      case Success(value: final fresh):
        final renewed = StoredSession(
          account: session.account,
          tokens: session.tokens.renewedBy(fresh),
        );
        _session = renewed;
        // Échec sans gravité : le jeton de rafraîchissement enregistré reste
        // valable et servira au prochain lancement.
        await _store.save(renewed);
        return Success(renewed);
    }
  }

  _Renewal _expire(StoredSession session) {
    _onExpired(session.account);
    return const Err(SessionFailure.expired);
  }

  static Result<String, SessionFailure> _accessTokenOf(_Renewal renewal) =>
      renewal.fold((session) => Success(session.tokens.accessToken), Err.new);
}
