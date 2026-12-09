import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Application name, shown in the window title and on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'YT Music Client'**
  String get appTitle;

  /// Short sentence under the application name on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'Your YouTube Music library, everywhere, even offline.'**
  String get welcomeTagline;

  /// Main button of the welcome screen that starts the sign-in flow.
  ///
  /// In en, this message translates to:
  /// **'Sign in with YouTube Music'**
  String get welcomeSignInButton;

  /// Screen reader label of the progress indicator shown at launch while the saved session is restored.
  ///
  /// In en, this message translates to:
  /// **'Restoring your session'**
  String get authStartingLabel;

  /// Title of the home page, the first content page after signing in.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// Title of the sign-in page that shows the code to enter on Google.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// Screen reader label of the progress indicator shown while a sign-in code is requested.
  ///
  /// In en, this message translates to:
  /// **'Getting a sign-in code'**
  String get signInLoadingLabel;

  /// Instructions above the sign-in code. {url} is the Google page, e.g. www.google.com/device.
  ///
  /// In en, this message translates to:
  /// **'In your browser, go to {url}, sign in to your Google account, then enter this code:'**
  String signInInstructions(String url);

  /// Screen reader label of the sign-in code. {code} is the code spelled character by character.
  ///
  /// In en, this message translates to:
  /// **'Sign-in code: {code}'**
  String signInCodeSemantics(String code);

  /// Expiry of the sign-in code. {time} is a local time such as 10:45.
  ///
  /// In en, this message translates to:
  /// **'This code expires at {time}.'**
  String signInCodeExpiresAt(String time);

  /// Button that opens the Google page where the code is entered, in the system browser.
  ///
  /// In en, this message translates to:
  /// **'Open the Google page'**
  String get signInOpenGoogleButton;

  /// Button that copies the sign-in code to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy the code'**
  String get signInCopyCodeButton;

  /// Confirmation shown after the sign-in code was copied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get signInCodeCopied;

  /// Status shown while the app waits for the code to be entered on Google.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you to enter the code on Google…'**
  String get signInWaiting;

  /// Button that discards the current sign-in code and requests a new one.
  ///
  /// In en, this message translates to:
  /// **'Get a new code'**
  String get signInNewCodeButton;

  /// Sign-in error: the server cannot be reached. The first sign-in needs the network.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Check your network, then get a new code.'**
  String get signInFailureNetwork;

  /// Sign-in error: the code expired before the user entered it on Google.
  ///
  /// In en, this message translates to:
  /// **'The code has expired before being entered. Get a new code to try again.'**
  String get signInFailureExpired;

  /// Sign-in error: the user refused access on the Google consent page.
  ///
  /// In en, this message translates to:
  /// **'Access was refused on the Google page. Get a new code to try again.'**
  String get signInFailureDenied;

  /// Sign-in error: the chosen account has no YouTube channel, so it cannot be identified.
  ///
  /// In en, this message translates to:
  /// **'This Google account has no YouTube channel. Choose an account with a channel, or create one on YouTube.'**
  String get signInFailureNoChannel;

  /// Sign-in error: the server or Google is temporarily unavailable.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is temporarily unavailable. Try again in a few minutes.'**
  String get signInFailureUnavailable;

  /// Sign-in error: the secure storage of the device refused to save the session.
  ///
  /// In en, this message translates to:
  /// **'Your session could not be saved on this device. Get a new code to try again.'**
  String get signInFailureStorage;

  /// Sign-in error: unexpected answer from the server.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Get a new code to try again.'**
  String get signInFailureUnexpected;

  /// Shown on the welcome screen when Google refused to renew the session. {name} is the display name of the YouTube channel that was signed in.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again with {name} to pick up where you left off: nothing has been lost.'**
  String welcomeSessionExpired(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
