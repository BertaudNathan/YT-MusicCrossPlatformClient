import 'dart:math';

import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';

/// Attente avant le prochain essai, après [attempts] essais manqués :
/// 30 s, doublée à chaque fois, une heure au plus.
Duration backoffAfter(int attempts) {
  const first = Duration(seconds: 30);
  const longest = Duration(hours: 1);
  final factor = pow(2, min(attempts, 7)).toInt();
  final wait = first * factor;
  return wait > longest ? longest : wait;
}

/// Rejoue la file d'envoi dans l'ordre (offline.md) : une modification
/// envoyée est oubliée, une refusée marquée en échec ; au premier échec
/// temporaire, la file attend, pour garder l'ordre.
final class ReplayOutbox {
  const new(this._outbox, this._senders, this._clock);

  final Outbox _outbox;
  final Map<String, ChangeSender> _senders;
  final Clock _clock;

  /// Envoie ce qui peut l'être ; renvoie l'heure du prochain essai prévu, ou
  /// `null` s'il n'y en a pas.
  Future<DateTime?> call() async {
    for (final change in await _outbox.pending()) {
      final now = _clock.now();
      final due = change.nextAttemptAt;
      if (due != null && due.isAfter(now)) return due;
      final sender = _senders[change.operation];
      final outcome = sender == null
          ? SendOutcome.rejected
          : await sender.send(change);
      switch (outcome) {
        case SendOutcome.sent:
          await _outbox.remove(change.id);
        case SendOutcome.rejected:
          await _outbox.markFailed(change.id);
        case SendOutcome.signedOut:
          return null;
        case SendOutcome.retryLater:
          final next = now.add(backoffAfter(change.attempts));
          await _outbox.postpone(change.id, until: next);
          return next;
      }
    }
    return null;
  }
}
