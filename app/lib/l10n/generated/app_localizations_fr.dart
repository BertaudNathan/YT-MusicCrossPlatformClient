// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'YT Music Client';

  @override
  String get welcomeTagline =>
      'Votre bibliothèque YouTube Music, partout, même hors connexion.';

  @override
  String get welcomeSignInButton => 'Se connecter avec YouTube Music';

  @override
  String get authStartingLabel => 'Restauration de votre session';

  @override
  String get homeTitle => 'Accueil';

  @override
  String get signInTitle => 'Connexion';

  @override
  String get signInLoadingLabel => 'Obtention d\'un code de connexion';

  @override
  String signInInstructions(String url) {
    return 'Dans votre navigateur, allez sur $url, connectez-vous à votre compte Google, puis saisissez ce code :';
  }

  @override
  String signInCodeSemantics(String code) {
    return 'Code de connexion : $code';
  }

  @override
  String signInCodeExpiresAt(String time) {
    return 'Ce code expire à $time.';
  }

  @override
  String get signInOpenGoogleButton => 'Ouvrir la page Google';

  @override
  String get signInCopyCodeButton => 'Copier le code';

  @override
  String get signInCodeCopied => 'Code copié';

  @override
  String get signInWaiting => 'En attente de la saisie du code sur Google…';

  @override
  String get signInNewCodeButton => 'Obtenir un nouveau code';

  @override
  String get signInFailureNetwork =>
      'Pas de connexion au serveur. Vérifiez votre réseau, puis demandez un nouveau code.';

  @override
  String get signInFailureExpired =>
      'Le code a expiré avant d\'être saisi. Demandez un nouveau code pour réessayer.';

  @override
  String get signInFailureDenied =>
      'L\'accès a été refusé sur la page Google. Demandez un nouveau code pour réessayer.';

  @override
  String get signInFailureNoChannel =>
      'Ce compte Google n\'a pas de chaîne YouTube. Choisissez un compte qui en a une, ou créez-en une sur YouTube.';

  @override
  String get signInFailureUnavailable =>
      'La connexion est temporairement indisponible. Réessayez dans quelques minutes.';

  @override
  String get signInFailureStorage =>
      'Votre session n\'a pas pu être enregistrée sur cet appareil. Demandez un nouveau code pour réessayer.';

  @override
  String get signInFailureUnexpected =>
      'Une erreur est survenue. Demandez un nouveau code pour réessayer.';

  @override
  String welcomeSessionExpired(String name) {
    return 'Votre session a expiré. Reconnectez-vous avec $name pour reprendre là où vous en étiez : rien n\'a été perdu.';
  }
}
