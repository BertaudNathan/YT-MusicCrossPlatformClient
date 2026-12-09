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

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInLoadingLabel => 'Getting a sign-in code';

  @override
  String signInInstructions(String url) {
    return 'In your browser, go to $url, sign in to your Google account, then enter this code:';
  }

  @override
  String signInCodeSemantics(String code) {
    return 'Sign-in code: $code';
  }

  @override
  String signInCodeExpiresAt(String time) {
    return 'This code expires at $time.';
  }

  @override
  String get signInOpenGoogleButton => 'Open the Google page';

  @override
  String get signInCopyCodeButton => 'Copy the code';

  @override
  String get signInCodeCopied => 'Code copied';

  @override
  String get signInWaiting => 'Waiting for you to enter the code on Google…';

  @override
  String get signInNewCodeButton => 'Get a new code';

  @override
  String get signInFailureNetwork =>
      'No connection to the server. Check your network, then get a new code.';

  @override
  String get signInFailureExpired =>
      'The code has expired before being entered. Get a new code to try again.';

  @override
  String get signInFailureDenied =>
      'Access was refused on the Google page. Get a new code to try again.';

  @override
  String get signInFailureNoChannel =>
      'This Google account has no YouTube channel. Choose an account with a channel, or create one on YouTube.';

  @override
  String get signInFailureUnavailable =>
      'Sign-in is temporarily unavailable. Try again in a few minutes.';

  @override
  String get signInFailureStorage =>
      'Your session could not be saved on this device. Get a new code to try again.';

  @override
  String get signInFailureUnexpected =>
      'Something went wrong. Get a new code to try again.';

  @override
  String welcomeSessionExpired(String name) {
    return 'Your session has expired. Sign in again with $name to pick up where you left off: nothing has been lost.';
  }
}
