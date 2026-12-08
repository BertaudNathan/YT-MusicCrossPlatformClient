import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Explication affichée pour un échec de connexion (i18n.md : le domaine ne
/// porte que des codes).
String signInFailureMessage(AppLocalizations l10n, SignInFailure failure) {
  return switch (failure) {
    SignInFailure.network => l10n.signInFailureNetwork,
    SignInFailure.expired => l10n.signInFailureExpired,
    SignInFailure.denied => l10n.signInFailureDenied,
    SignInFailure.noChannel => l10n.signInFailureNoChannel,
    SignInFailure.unavailable => l10n.signInFailureUnavailable,
    SignInFailure.storage => l10n.signInFailureStorage,
    _ => l10n.signInFailureUnexpected,
  };
}
