import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/stats/domain/listening_retention.dart';

/// Durée gardée dans les réglages de l'espace chiffré du compte.
final class DriftListeningRetentionStore implements ListeningRetentionStore {
  const new(this._db);

  static const _name = 'listening_retention_years';

  final SpaceDatabase _db;

  @override
  Future<ListeningRetention> load() async {
    final years = await _db.setting(_name);
    return ListeningRetention.values
            .where((retention) => '${retention.years}' == years)
            .firstOrNull ??
        ListeningRetention.standard;
  }

  @override
  Future<void> save(ListeningRetention retention) =>
      _db.saveSetting(_name, '${retention.years}');
}
