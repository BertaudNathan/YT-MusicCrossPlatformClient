// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'YT Music Client';

  @override
  String get welcomeTagline =>
      'Your YouTube Music library, everywhere, even offline.';

  @override
  String get welcomeSignInButton => 'Sign in with YouTube Music';

  @override
  String get authStartingLabel => 'Restoring your session';

  @override
  String get homeTitle => 'Home';
}
