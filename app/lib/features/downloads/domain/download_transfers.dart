import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';

/// Ce qui arrive à un transfert.
@immutable
sealed class TransferEvent {
  const new(this.id);

  final DownloadId id;
}

/// Part reçue, de 0 à 1.
final class TransferProgress extends TransferEvent {
  const new(super.id, this.fraction);

  final double fraction;
}

/// Audio reçu en entier, en clair, à [path] : à chiffrer et effacer aussitôt.
final class TransferReceived extends TransferEvent {
  const new(super.id, this.path);

  final String path;
}

/// Réseau perdu malgré les nouveaux essais : à refaire au retour du réseau.
final class TransferInterrupted extends TransferEvent {
  const new(super.id);
}

/// YouTube bloque le serveur pour un moment (ADR 0041) : à refaire plus tard.
final class TransferPostponed extends TransferEvent {
  const new(super.id);
}

/// Refusé pour de bon : titre indisponible, erreur du serveur, disque plein.
final class TransferFailed extends TransferEvent {
  const new(super.id);
}

/// Transferts d'audio en arrière-plan (ADR 0028), app fermée comprise.
abstract interface class DownloadTransfers {
  /// Suit les transferts, ceux finis pendant que l'app était fermée d'abord ;
  /// doit être écouté avant [enqueue].
  Stream<TransferEvent> get events;

  /// Reprend le suivi ; à appeler une fois [events] écouté.
  Future<void> start();

  /// Demande l'audio de ces titres, dans l'ordre. Sans jeton valide, rien ne
  /// part.
  Future<void> enqueue(List<DownloadId> ids);

  /// Fait attendre aux transferts, en cours compris, un réseau sans compter
  /// les données ([only]), ou les laisse passer par tout réseau
  /// (US-OFFLINE-03). Sans effet là où le système ne le sait pas (desktop).
  Future<void> useWifiOnly({required bool only});

  /// Transferts en cours ou en file.
  Future<Set<DownloadId>> active();

  /// Audio déjà reçu mais pas encore chiffré, ou `null`.
  Future<String?> receivedPathOf(DownloadId id);

  /// Arrête ces transferts et efface ce qu'ils ont reçu.
  Future<void> cancel(Iterable<DownloadId> ids);

  /// Arrête le suivi ; les transferts continuent.
  Future<void> close();
}
