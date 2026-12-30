import 'package:ytmusic_client/features/stats/application/listening_recorder.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';
import 'package:ytmusic_client/features/stats/domain/listening_store.dart';

/// Supprime des écoutes du compte connecté (US-PRIVACY-04).
final class EraseListening {
  const new(this._store, this._recorder);

  final ListeningStore _store;

  /// `null` quand rien n'est enregistré.
  final ListeningRecorder? _recorder;

  /// Rend `false` si la suppression a échoué.
  Future<bool> call(ListeningScope scope) {
    // D'abord : l'écoute en cours est enregistrée régulièrement, et
    // reviendrait juste après la suppression.
    _recorder?.forget(scope);
    return _store.erase(scope).then((_) => true).onError((_, _) => false);
  }
}
