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
}
