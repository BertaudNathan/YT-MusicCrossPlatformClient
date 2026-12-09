import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';

/// Réponse d'une vérification pendant la connexion par code.
@immutable
sealed class PollResult {
  const new();
}

/// L'utilisateur n'a pas encore validé le code.
final class PollPending extends PollResult {
  const new();
}

/// Google demande d'espacer les vérifications.
final class PollSlowDown extends PollResult {
  const new();
}

/// Le code est validé : les jetons sont disponibles.
final class PollGranted extends PollResult {
  const new(this.tokens);

  /// Jetons de la nouvelle session.
  final SessionTokens tokens;
}
