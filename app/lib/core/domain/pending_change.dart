import 'package:meta/meta.dart';

/// Modification faite sur l'appareil, en attente d'envoi au compte
/// (`PendingChange`, offline.md) : déjà appliquée localement, rejouée au
/// serveur dans l'ordre. Chaque opération est idempotente.
@immutable
final class PendingChange {
  /// Modification relue telle quelle ; [Outbox.put] la crée.
  const new({
    required this.id,
    required this.operation,
    required this.target,
    required this.payload,
    required this.createdAt,
    this.attempts = 0,
    this.nextAttemptAt,
    this.failed = false,
  });

  /// Identifiant unique : une modification remplacée en reçoit un nouveau.
  final String id;

  /// Genre de modification, propre à qui l'envoie (`track.rating`).
  final String operation;

  /// Élément modifié (identifiant d'un titre, d'une playlist).
  final String target;

  /// Détail de la modification, au format choisi par qui l'envoie.
  final String payload;

  /// Heure de la modification, en UTC : l'ordre d'envoi.
  final DateTime createdAt;

  /// Envois tentés sans succès.
  final int attempts;

  /// Pas d'envoi avant cette heure (UTC) ; `null` : dès que possible.
  final DateTime? nextAttemptAt;

  /// Refusée pour de bon : plus envoyée, montrée à l'utilisateur.
  final bool failed;
}

/// Issue de l'envoi d'une modification.
enum SendOutcome {
  /// Enregistrée par le compte.
  sent,

  /// Échec temporaire (réseau, serveur, quota) : nouvel essai plus tard.
  retryLater,

  /// Refusée pour de bon (élément disparu, requête invalide).
  rejected,

  /// Session refusée : rien n'est envoyé avant la reconnexion.
  signedOut,
}

/// Envoie au compte les modifications d'une opération.
abstract interface class ChangeSender {
  Future<SendOutcome> send(PendingChange change);
}

/// File d'envoi des modifications (outbox), gardée dans l'espace du compte.
abstract interface class Outbox {
  /// Ajoute une modification faite à [at], en remplaçant celle de même
  /// [operation] et [target], en attente ou refusée : seule la dernière
  /// compte, et réessayer l'ancienne ne doit pas l'écraser.
  Future<void> put({
    required String operation,
    required String target,
    required String payload,
    required DateTime at,
  });

  /// Toutes les modifications, échouées comprises, dans l'ordre, puis à
  /// chaque changement.
  Stream<List<PendingChange>> watch();

  /// Modifications à envoyer, dans l'ordre.
  Future<List<PendingChange>> pending();

  /// Oublie une modification envoyée.
  Future<void> remove(String id);

  /// Compte un essai manqué ; pas de nouvel essai avant [until].
  Future<void> postpone(String id, {required DateTime until});

  /// Marque une modification refusée pour de bon.
  Future<void> markFailed(String id);

  /// Remet une modification à envoyer, comme neuve : sans essai compté ni
  /// attente (US-OFFLINE-06).
  Future<void> retry(String id);
}
