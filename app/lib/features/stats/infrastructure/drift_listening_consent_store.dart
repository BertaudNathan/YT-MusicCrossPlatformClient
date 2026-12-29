import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';

/// Choix gardé dans les réglages de l'espace chiffré du compte (ADR 0035).
final class DriftListeningConsentStore implements ListeningConsentStore {
  const new(this._db);

  static const _name = 'listening_history';
  static const _on = 'on';
  static const _off = 'off';

  final SpaceDatabase _db;

  @override
  Future<bool?> load() async => switch (await _db.setting(_name)) {
    _on => true,
    _off => false,
    _ => null,
  };

  @override
  Future<void> save({required bool allowed}) =>
      _db.saveSetting(_name, allowed ? _on : _off);
}
