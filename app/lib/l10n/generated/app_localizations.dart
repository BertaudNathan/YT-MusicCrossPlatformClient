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

  /// Name of the browser tab: the page, then the app.
  ///
  /// In en, this message translates to:
  /// **'{page} – {app}'**
  String documentTitle(String page, String app);

  /// Name of the full screen player in the browser tab.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get documentPlayer;

  /// Name of an album page in the browser tab.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get documentAlbum;

  /// Name of an artist page in the browser tab.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get documentArtist;

  /// Name of a playlist page in the browser tab.
  ///
  /// In en, this message translates to:
  /// **'Playlist'**
  String get documentPlaylist;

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

  /// Title of the privacy policy page, also used for its link on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get legalPrivacyTitle;

  /// Title of the legal notice page (French 'mentions légales'), also used for its link on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'Legal notice'**
  String get legalNoticeTitle;

  /// Title of the accessibility statement page, also used for its link on the welcome screen.
  ///
  /// In en, this message translates to:
  /// **'Accessibility statement'**
  String get legalAccessibilityTitle;

  /// Footer of every legal page. {date} is the date the text was last changed.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String legalLastUpdated(DateTime date);

  /// Privacy policy: heading of the summary section.
  ///
  /// In en, this message translates to:
  /// **'In short'**
  String get legalPrivacySummaryHeading;

  /// Privacy policy: plain-language summary.
  ///
  /// In en, this message translates to:
  /// **'The app collects nothing for us. Your data stays on your device, except what Google needs so that you can use your YouTube Music account. No ads, no tracking, no audience measurement.'**
  String get legalPrivacySummaryBody;

  /// Privacy policy: heading of the section naming the data controller.
  ///
  /// In en, this message translates to:
  /// **'Who is responsible'**
  String get legalPrivacyControllerHeading;

  /// Privacy policy: data controller and how to contact them. Keep the URL unchanged.
  ///
  /// In en, this message translates to:
  /// **'Nathan Bertaud, who publishes this app as part of a student project (Master\'s degree).\n\nContact: open an issue at https://github.com/BertaudNathan/YT-MusicCrossPlatformClient/issues. Issues are public: describe your request without any personal data, and we will suggest a private way to continue.'**
  String get legalPrivacyControllerBody;

  /// Privacy policy: heading of the list of personal data.
  ///
  /// In en, this message translates to:
  /// **'What data the app handles'**
  String get legalPrivacyDataHeading;

  /// Privacy policy: list of the personal data the app handles, and where it is kept.
  ///
  /// In en, this message translates to:
  /// **'• Your YouTube account: the name and identifier of your channel, to show who is signed in.\n• Your Google sign-in tokens, so that the app can reach your YouTube Music account on your behalf. Your password never goes through the app: you sign in on Google\'s own page.\n\nBoth stay on your device, in the system\'s secure storage (Keychain, Keystore or equivalent). The next section lists what else the app keeps. This policy is updated before the app handles any new data.'**
  String get legalPrivacyDataBody;

  /// Privacy policy: heading of the list of data the app keeps on the device.
  ///
  /// In en, this message translates to:
  /// **'What stays on your device'**
  String get legalPrivacyDeviceHeading;

  /// Privacy policy: list of the data kept on the device, per account (encrypted space) and for the whole device. Keep the quoted label identical to the sign-out checkbox.
  ///
  /// In en, this message translates to:
  /// **'For each account, in a database encrypted with a key of its own:\n• your 10 recent searches (the text only), and their results for 30 minutes, to open them again without a network;\n• the last 10 album and artist pages you opened;\n• the queue and where playback stopped, to resume it after a restart;\n• your library as of its last sync: your playlists (title, number of tracks, visibility), your liked songs, and the description and tracks of the playlists you opened;\n• the images you chose for your playlists;\n• the tracks you downloaded, with the time you asked for them and the time you last played them, used to free up space; their lyrics, unless you choose otherwise; their audio is encrypted next to it;\n• your listening history, if you agreed to it, for your statistics: each track you played, its artists, when and for how long; neither the device nor the place; it is not sent anywhere;\n• the changes that are not sent to your account yet, until they are: songs liked or unliked, playlists created, edited or deleted, tracks added, removed or moved in them.\n\nThis database can\'t be read from another account on the same device. It is kept when you sign out, so you find everything again, and deleted if you tick \"Also delete my data from this device\". On the web, nothing is written: these data are kept in memory until the page is closed.\n\nFor every account on the device: your display settings (language, theme, reduced motion), your audio quality on Wi-Fi and on mobile data, and your download choices (Wi-Fi, quality, lyrics, storage limit), which say nothing about you.'**
  String get legalPrivacyDeviceBody;

  /// Privacy policy: heading of the section about the project's relay server.
  ///
  /// In en, this message translates to:
  /// **'The project server'**
  String get legalPrivacyServerHeading;

  /// Privacy policy: what the project server does and keeps.
  ///
  /// In en, this message translates to:
  /// **'To sign you in with Google, and to reach YouTube, the app goes through a server run by the project. What you search for, the songs you play and your library go through it, but it keeps no account, no token, no search and no library: it only relays each request. To play a song or show its lyrics, it asks YouTube for them without your account, and remembers where to fetch the audio for one hour at most, without knowing who asked. Its technical logs are kept for 30 days at most, with a shortened IP address and without any token, search, song or account identifier. It will be hosted in the European Union.'**
  String get legalPrivacyServerBody;

  /// Privacy policy: heading of the recipients section.
  ///
  /// In en, this message translates to:
  /// **'Who receives your data'**
  String get legalPrivacyRecipientsHeading;

  /// Privacy policy: recipients of the data. Keep the URL unchanged.
  ///
  /// In en, this message translates to:
  /// **'Google, under its own privacy policy: https://policies.google.com/privacy.\n• With your account: sign-in, your channel and your library, through the YouTube Data API.\n• Without your account: your searches, the album and artist pages, the audio and the lyrics of the songs, asked by the project server; the artwork, downloaded by your device.\n\nLRCLIB (https://lrclib.net), an open lyrics database: when YouTube Music does not have the lyrics you display, or not their timing, the project server asks it for that title and artist, with nothing that identifies you, not even your IP address.\n\nNothing is sold or shared with anyone else.'**
  String get legalPrivacyRecipientsBody;

  /// Privacy policy: heading of the legal basis and retention section.
  ///
  /// In en, this message translates to:
  /// **'Why, and for how long'**
  String get legalPrivacyRetentionHeading;

  /// Privacy policy: legal basis (performance of the service) and retention periods.
  ///
  /// In en, this message translates to:
  /// **'These data are needed to provide the service you ask for: that is their legal basis. Your tokens are kept until you sign out. Your recent searches until you clear them, and their results 30 minutes. Your listening history, for the time you choose in the settings: by default, this year and the year before. The other data of your account stay on the device, replaced as you use the app, until you delete them, or until you have not opened this account for 1, 2 or 5 years, depending on how long you keep your history: everything is then deleted the next time another account opens the app. The server logs, 30 days at most.'**
  String get legalPrivacyRetentionBody;

  /// Privacy policy: heading of the data subject rights section.
  ///
  /// In en, this message translates to:
  /// **'Your rights'**
  String get legalPrivacyRightsHeading;

  /// Privacy policy: GDPR rights, how to revoke access and how to complain. Keep the URLs unchanged.
  ///
  /// In en, this message translates to:
  /// **'You can access, correct, delete or take away your data, and object to their use. In the settings, you can export your listening history and statistics (JSON or CSV), stop the recording and delete what is recorded. To stop everything at once, remove the app\'s access from your Google account: https://myaccount.google.com/permissions. For any other request, contact us as shown above. You can also complain to the CNIL, the French data protection authority: https://www.cnil.fr.'**
  String get legalPrivacyRightsBody;

  /// Legal notice: heading of the publisher section.
  ///
  /// In en, this message translates to:
  /// **'Publisher'**
  String get legalNoticePublisherHeading;

  /// Legal notice: who publishes the app and how to contact them. Keep the name and URL unchanged.
  ///
  /// In en, this message translates to:
  /// **'This app is published by Nathan Bertaud, as an individual, as part of a student project (Master\'s degree). Publication director: Nathan Bertaud.\n\nContact: https://github.com/BertaudNathan/YT-MusicCrossPlatformClient/issues'**
  String get legalNoticePublisherBody;

  /// Legal notice: heading of the hosting section.
  ///
  /// In en, this message translates to:
  /// **'Hosting'**
  String get legalNoticeHostingHeading;

  /// Legal notice: who hosts the code, the downloads and the server. Keep the address unchanged.
  ///
  /// In en, this message translates to:
  /// **'The source code and the app downloads are hosted by GitHub, Inc., 88 Colin P. Kelly Jr. Street, San Francisco, CA 94107, United States.\n\nThe project server is not publicly hosted yet: the name, address and phone number of its host will be given here when it is first deployed.'**
  String get legalNoticeHostingBody;

  /// Legal notice: heading of the trademark section. Brand names are not translated.
  ///
  /// In en, this message translates to:
  /// **'YouTube and YouTube Music'**
  String get legalNoticeTrademarksHeading;

  /// Legal notice: trademark and non-affiliation statement.
  ///
  /// In en, this message translates to:
  /// **'YouTube and YouTube Music are trademarks of Google LLC. This app is not affiliated with, endorsed or sponsored by Google. Music, videos, titles, lyrics and artwork belong to their rights holders.'**
  String get legalNoticeTrademarksBody;

  /// Legal notice: heading of the personal data section.
  ///
  /// In en, this message translates to:
  /// **'Personal data'**
  String get legalNoticeDataHeading;

  /// Legal notice: pointer to the privacy policy.
  ///
  /// In en, this message translates to:
  /// **'How the app handles your data is explained in the privacy policy, which you can read from the welcome screen without signing in.'**
  String get legalNoticeDataBody;

  /// Accessibility statement: heading of the commitment section.
  ///
  /// In en, this message translates to:
  /// **'Our commitment'**
  String get legalAccessibilityCommitmentHeading;

  /// Accessibility statement: commitment and target standard.
  ///
  /// In en, this message translates to:
  /// **'We want everyone to be able to use this app, including with a screen reader, a keyboard, larger text or higher contrast. The target is the French accessibility standard RGAA 4.1, based on WCAG 2.2 level AA.'**
  String get legalAccessibilityCommitmentBody;

  /// Accessibility statement: heading of the compliance status section.
  ///
  /// In en, this message translates to:
  /// **'Compliance status'**
  String get legalAccessibilityStatusHeading;

  /// Accessibility statement: official compliance status. 'not compliant' / 'non conforme' is the RGAA wording when no audit was done.
  ///
  /// In en, this message translates to:
  /// **'The app is not compliant with RGAA 4.1. A partial audit of the main journeys, done on 30 December 2026, found ten problems, fixed since. The app still has to be tried with the TalkBack, VoiceOver and NVDA screen readers, and the RGAA criteria assessed one by one, so no compliance rate is given.'**
  String get legalAccessibilityStatusBody;

  /// Accessibility statement: heading of the list of automated checks.
  ///
  /// In en, this message translates to:
  /// **'What is already checked'**
  String get legalAccessibilityCheckedHeading;

  /// Accessibility statement: what automated tests already check.
  ///
  /// In en, this message translates to:
  /// **'Automated tests check every screen for:\n• text contrast of at least 4.5:1;\n• touch targets of at least 48 × 48 dp;\n• a name read by screen readers on every control.'**
  String get legalAccessibilityCheckedBody;

  /// Accessibility statement: heading of the feedback section.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get legalAccessibilityFeedbackHeading;

  /// Accessibility statement: how to report an accessibility problem. Keep the URL unchanged.
  ///
  /// In en, this message translates to:
  /// **'If you cannot use part of the app, tell us at https://github.com/BertaudNathan/YT-MusicCrossPlatformClient/issues: we will help you reach the content another way and fix the problem.'**
  String get legalAccessibilityFeedbackBody;

  /// Accessibility statement: heading of the remedies section.
  ///
  /// In en, this message translates to:
  /// **'Remedies'**
  String get legalAccessibilityRemediesHeading;

  /// Accessibility statement: remedies. 'Défenseur des droits' is a French institution name, keep it. Keep the URL unchanged.
  ///
  /// In en, this message translates to:
  /// **'If you reported a problem and did not get a satisfactory answer, you can contact the Défenseur des droits, the French rights ombudsman: https://www.defenseurdesdroits.fr.'**
  String get legalAccessibilityRemediesBody;

  /// Sign-out button on the home page (icon tooltip and screen reader label), and confirm button of the sign-out dialog.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutButton;

  /// Title of the dialog that confirms signing out.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmTitle;

  /// Body of the dialog that confirms signing out.
  ///
  /// In en, this message translates to:
  /// **'Your session is removed from this device and the app\'s access to your Google account is revoked. You can sign in again at any time with a code.'**
  String get signOutConfirmMessage;

  /// Generic button that closes a dialog without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Checkbox of the sign-out dialog, unchecked by default, that also erases the account's local space.
  ///
  /// In en, this message translates to:
  /// **'Also delete my data from this device'**
  String get signOutEraseLabel;

  /// Under the erase checkbox of the sign-out dialog. {size} is a formatted size such as 12.5 MB.
  ///
  /// In en, this message translates to:
  /// **'{size} used. This account\'s history, statistics and downloads on this device will be permanently deleted.'**
  String signOutEraseDetail(String size);

  /// A size in bytes. {size} is a formatted number.
  ///
  /// In en, this message translates to:
  /// **'{size} B'**
  String byteSizeBytes(String size);

  /// A size in kilobytes (1,000 bytes). {size} is a formatted number such as 12.5.
  ///
  /// In en, this message translates to:
  /// **'{size} kB'**
  String byteSizeKilobytes(String size);

  /// A size in megabytes (1,000,000 bytes). {size} is a formatted number such as 12.5.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String byteSizeMegabytes(String size);

  /// A size in gigabytes (10^9 bytes). {size} is a formatted number such as 1.2.
  ///
  /// In en, this message translates to:
  /// **'{size} GB'**
  String byteSizeGigabytes(String size);

  /// Screen reader label of the signed-in channel shown in the home page bar. {name} is the YouTube channel name.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String homeSignedInAs(String name);

  /// Button (and its confirmation) that signs out, keeping local data, and shows a new sign-in code to pick another account or channel.
  ///
  /// In en, this message translates to:
  /// **'Switch account'**
  String get switchAccountButton;

  /// Title of the dialog that confirms switching account.
  ///
  /// In en, this message translates to:
  /// **'Switch account?'**
  String get switchAccountConfirmTitle;

  /// Body of the dialog that confirms switching account. {name} is the current YouTube channel name.
  ///
  /// In en, this message translates to:
  /// **'{name} will be signed out; its data stays on this device. A new code appears: on the Google page, pick the account or channel to use.'**
  String switchAccountConfirmMessage(String name);

  /// Title of the search page.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// Tooltip and screen reader label of the home page button that opens the search page.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchOpenButton;

  /// Label of the search text field, telling what can be searched.
  ///
  /// In en, this message translates to:
  /// **'Songs, albums, artists, playlists'**
  String get searchFieldLabel;

  /// Tooltip of the button inside the search field that empties it.
  ///
  /// In en, this message translates to:
  /// **'Clear the text'**
  String get searchClearFieldButton;

  /// Screen reader label of the row of filter chips under the search field.
  ///
  /// In en, this message translates to:
  /// **'Kind of results'**
  String get searchFiltersLabel;

  /// Filter chip: results of every kind.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get searchFilterAll;

  /// Filter chip: only songs.
  ///
  /// In en, this message translates to:
  /// **'Songs'**
  String get searchFilterSongs;

  /// Filter chip: only music videos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get searchFilterVideos;

  /// Filter chip: only albums and singles.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get searchFilterAlbums;

  /// Filter chip: only artists.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get searchFilterArtists;

  /// Filter chip: only playlists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get searchFilterPlaylists;

  /// Screen reader label of the progress indicator shown while searching.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get searchLoadingLabel;

  /// Hint shown when a search finds nothing.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling or try another kind of results.'**
  String get searchNoResultHint;

  /// Kind of a search result: a song.
  ///
  /// In en, this message translates to:
  /// **'Song'**
  String get searchKindSong;

  /// Kind of a search result: a music video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get searchKindVideo;

  /// Kind of a search result: an album or single.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get searchKindAlbum;

  /// Kind of a search result: an artist.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get searchKindArtist;

  /// Kind of a search result: a playlist.
  ///
  /// In en, this message translates to:
  /// **'Playlist'**
  String get searchKindPlaylist;

  /// Badge on a result with explicit lyrics, also read by screen readers.
  ///
  /// In en, this message translates to:
  /// **'Explicit'**
  String get searchExplicitLabel;

  /// Heading of the list of recent searches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecentTitle;

  /// Button that erases every recent search from the device.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get searchRecentClearButton;

  /// Shown on the search page before any search, when there is no recent search.
  ///
  /// In en, this message translates to:
  /// **'Search for songs, albums, artists and playlists. Your recent searches stay on this device.'**
  String get searchRecentEmpty;

  /// Shown when the search fails because there is no connection.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Searching the catalogue needs a connection.'**
  String get searchFailureOffline;

  /// Shown when the server or YouTube Music is temporarily unavailable.
  ///
  /// In en, this message translates to:
  /// **'YouTube Music isn\'t responding. Try again in a moment.'**
  String get searchFailureUnavailable;

  /// Shown when the search is refused because the session ended.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again to search.'**
  String get searchFailureSignedOut;

  /// Shown when the search fails for an unexpected reason.
  ///
  /// In en, this message translates to:
  /// **'The search didn\'t work. Try again.'**
  String get searchFailureUnexpected;

  /// Button that runs the failed search again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get searchRetryButton;

  /// Separator between the details of a search result (kind, artists, duration). Keep the spaces.
  ///
  /// In en, this message translates to:
  /// **' · '**
  String get searchDetailsSeparator;

  /// Number of results of a search, shown above the list and announced to screen readers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{1 result} other{{count} results}}'**
  String searchResultCount(int count);

  /// Screen reader name of the row of searches suggested while typing (recent searches, then YouTube Music suggestions).
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get searchSuggestionsLabel;

  /// Screen reader label of a suggested search that comes from the recent searches kept on the device.
  ///
  /// In en, this message translates to:
  /// **'{query}, recent search'**
  String searchSuggestionRecent(String query);

  /// Tooltip of the button that removes one recent search.
  ///
  /// In en, this message translates to:
  /// **'Remove “{query}” from recent searches'**
  String searchRecentForgetButton(String query);

  /// Duration or position in a track, minutes and two-digit seconds (e.g. 5:38).
  ///
  /// In en, this message translates to:
  /// **'{minutes}:{seconds}'**
  String durationMinutesSeconds(String minutes, String seconds);

  /// Button that resumes playback.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlayButton;

  /// Button that pauses playback.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPauseButton;

  /// Button that goes back to the previous track, or to the start of the current one.
  ///
  /// In en, this message translates to:
  /// **'Previous track'**
  String get playerPreviousButton;

  /// Button that skips to the next track.
  ///
  /// In en, this message translates to:
  /// **'Next track'**
  String get playerNextButton;

  /// Screen reader label of the slider that moves within the track.
  ///
  /// In en, this message translates to:
  /// **'Position in the track'**
  String get playerSeekLabel;

  /// Screen reader label of the indicator shown while a track loads.
  ///
  /// In en, this message translates to:
  /// **'Loading the track'**
  String get playerLoadingLabel;

  /// Shown when a track is removed, private or blocked; the next track plays.
  ///
  /// In en, this message translates to:
  /// **'This track can\'t be played.'**
  String get playerFailureUnavailable;

  /// Shown when a track cannot be streamed without network.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. This track needs a connection.'**
  String get playerFailureOffline;

  /// Shown when YouTube temporarily refuses the server because of too many requests; playback stops.
  ///
  /// In en, this message translates to:
  /// **'YouTube is limiting requests for now. Try again later.'**
  String get playerFailureBlocked;

  /// Shown on the web, where tracks cannot be played yet.
  ///
  /// In en, this message translates to:
  /// **'Playback is available in the installed app.'**
  String get playerFailureUnsupported;

  /// Shown when a track's stream fails for another reason; the next track plays.
  ///
  /// In en, this message translates to:
  /// **'This track couldn\'t be played.'**
  String get playerFailureUnexpected;

  /// Announced to screen readers when a track starts.
  ///
  /// In en, this message translates to:
  /// **'Now playing {title}'**
  String playerNowPlaying(String title);

  /// Screen reader value of the position slider (e.g. 1:05 of 5:38).
  ///
  /// In en, this message translates to:
  /// **'{position} of {duration}'**
  String playerPositionValue(String position, String duration);

  /// Mini player button that opens the queue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get playerQueueButtonLabel;

  /// Title of the queue page.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get queueTitle;

  /// Heading above the track being played, on the queue page.
  ///
  /// In en, this message translates to:
  /// **'Now playing'**
  String get queueNowPlaying;

  /// Heading above the tracks to come, on the queue page.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get queueUpNext;

  /// Shown on the queue page when no track follows the current one.
  ///
  /// In en, this message translates to:
  /// **'No track after this one.'**
  String get queueNothingNext;

  /// Queue page message when nothing is playing.
  ///
  /// In en, this message translates to:
  /// **'Nothing is playing'**
  String get queueEmpty;

  /// Hint under the empty queue message.
  ///
  /// In en, this message translates to:
  /// **'Choose a track in the search to start listening.'**
  String get queueEmptyHint;

  /// Toggle button that shuffles the tracks to come; its on/off state is read separately.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get queueShuffleLabel;

  /// Repeat button label when nothing repeats; pressing it repeats the queue.
  ///
  /// In en, this message translates to:
  /// **'Repeat: off'**
  String get queueRepeatOff;

  /// Repeat button label when the whole queue repeats.
  ///
  /// In en, this message translates to:
  /// **'Repeat: queue'**
  String get queueRepeatAll;

  /// Repeat button label when the current track repeats.
  ///
  /// In en, this message translates to:
  /// **'Repeat: track'**
  String get queueRepeatOne;

  /// Tooltip of the menu button of a track.
  ///
  /// In en, this message translates to:
  /// **'More actions for {title}'**
  String queueTrackActions(String title);

  /// Queue or playlist action that moves a track one place earlier.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get queueMoveUp;

  /// Queue or playlist action that moves a track one place later.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get queueMoveDown;

  /// Queue action that removes a track.
  ///
  /// In en, this message translates to:
  /// **'Remove from queue'**
  String get queueRemove;

  /// Track action that plays the track right after the current one.
  ///
  /// In en, this message translates to:
  /// **'Play next'**
  String get trackPlayNext;

  /// Track action that adds the track at the end of the queue.
  ///
  /// In en, this message translates to:
  /// **'Add to queue'**
  String get trackAddToQueue;

  /// Button that likes the track, or no longer likes it; announced as selected when the track is liked. Kept in sync with the account.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get trackLike;

  /// Track action of a liked track that no longer likes it, on the device at once and then on the account.
  ///
  /// In en, this message translates to:
  /// **'Remove from liked tracks'**
  String get trackUnlike;

  /// Confirmation after choosing Play next.
  ///
  /// In en, this message translates to:
  /// **'{title} will play next'**
  String queueAddedNext(String title);

  /// Confirmation after choosing Add to queue.
  ///
  /// In en, this message translates to:
  /// **'{title} added to the queue'**
  String queueAdded(String title);

  /// Announced after a track is removed from the queue.
  ///
  /// In en, this message translates to:
  /// **'{title} removed from the queue'**
  String queueRemoved(String title);

  /// Name of the Android notification channel of the playback controls, shown in the system settings.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get playerNotificationChannel;

  /// Like button of the system media controls (notification, lock screen) for the current track.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get playerLikeButton;

  /// Accessible name of the mini player's track area, which opens the full-screen player: the action, then the track title and its artists.
  ///
  /// In en, this message translates to:
  /// **'Open the player, {title}, {artists}'**
  String playerOpenFullScreen(String title, String artists);

  /// Button that closes the full-screen player and returns to the previous page.
  ///
  /// In en, this message translates to:
  /// **'Minimize the player'**
  String get playerMinimize;

  /// Name of this file's language, written in that language (for example Français in French). Shown in the language list of the settings so everyone can find their own language.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNativeName;

  /// Tooltip and screen reader label of the home page button that opens the settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsOpenButton;

  /// Title of the settings page (language, theme, animations).
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Heading of the settings section where the app language is chosen.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// Language option that follows the language of the device (the default).
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get settingsLanguageSystem;

  /// Heading of the settings section where the colour theme is chosen.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeTitle;

  /// Theme option: light or dark like the device (the default).
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// Theme option: always light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// Theme option: always dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// Theme option: stronger contrast between text and background, light or dark like the device.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get settingsThemeHighContrast;

  /// Switch that removes movement from the app (panels, page changes), even if the device does not ask for it.
  ///
  /// In en, this message translates to:
  /// **'Reduce animations'**
  String get settingsReduceMotion;

  /// Explanation under the Reduce animations switch.
  ///
  /// In en, this message translates to:
  /// **'Panels and pages appear without moving, whatever the device setting.'**
  String get settingsReduceMotionDetail;

  /// Switch in the settings: when the queue ends, similar tracks are added.
  ///
  /// In en, this message translates to:
  /// **'Keep playing with a radio'**
  String get settingsContinueWithRadio;

  /// Explanation under the Keep playing with a radio switch.
  ///
  /// In en, this message translates to:
  /// **'When the queue ends, tracks similar to the last one follow. Needs a connection.'**
  String get settingsContinueWithRadioDetail;

  /// Settings section title: streaming quality, chosen separately on Wi-Fi and on mobile data.
  ///
  /// In en, this message translates to:
  /// **'Audio quality'**
  String get settingsAudioQualityTitle;

  /// Note under the audio quality title: the track playing keeps its quality.
  ///
  /// In en, this message translates to:
  /// **'Applies from the next track.'**
  String get settingsAudioQualityDetail;

  /// Heading of the quality used on Wi-Fi or Ethernet.
  ///
  /// In en, this message translates to:
  /// **'On Wi-Fi'**
  String get settingsAudioQualityUnmetered;

  /// Heading of the quality used on mobile data, counted against the data plan.
  ///
  /// In en, this message translates to:
  /// **'On mobile data'**
  String get settingsAudioQualityMobile;

  /// Audio quality option: about 50 kbit/s.
  ///
  /// In en, this message translates to:
  /// **'Low (saves data)'**
  String get settingsAudioQualityLow;

  /// Audio quality option: about 70 kbit/s.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get settingsAudioQualityNormal;

  /// Audio quality option: the best quality available.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get settingsAudioQualityHigh;

  /// Announced while an album or artist page loads.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get catalogPageLoading;

  /// Shown when the album or artist is unknown to YouTube Music, or its address is invalid.
  ///
  /// In en, this message translates to:
  /// **'This page no longer exists on YouTube Music.'**
  String get catalogPageNotFound;

  /// Shown when an album or artist page can't load without a network.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. This page needs a connection.'**
  String get catalogPageOffline;

  /// Shown when the session was refused while opening an album or artist page.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again to open this page.'**
  String get catalogPageSignedOut;

  /// Shown when an album or artist page fails for an unexpected reason.
  ///
  /// In en, this message translates to:
  /// **'This page couldn\'t be opened. Try again.'**
  String get catalogPageUnexpected;

  /// Button that plays the whole album from its first track.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get albumPlayButton;

  /// Screen reader label of an artist link on an album page.
  ///
  /// In en, this message translates to:
  /// **'Open {name}\'s page'**
  String albumOpenArtist(String name);

  /// Title of the section listing an artist's most played songs.
  ///
  /// In en, this message translates to:
  /// **'Top songs'**
  String get artistTopTracksTitle;

  /// Title of the section listing an artist's albums.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get artistAlbumsTitle;

  /// Title of the section listing an artist's singles and EPs.
  ///
  /// In en, this message translates to:
  /// **'Singles and EPs'**
  String get artistSinglesTitle;

  /// Menu action and screen reader action that opens the album of a track.
  ///
  /// In en, this message translates to:
  /// **'Go to album'**
  String get trackGoToAlbum;

  /// Menu action and screen reader action that opens the only artist of a track.
  ///
  /// In en, this message translates to:
  /// **'Go to artist'**
  String get trackGoToArtist;

  /// Menu action that lists the artists of a track, to open the page of one of them.
  ///
  /// In en, this message translates to:
  /// **'Go to artists'**
  String get trackGoToArtists;

  /// Title of the dialog listing the artists of a track, one row each with their photo.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get trackArtistsTitle;

  /// Menu action and screen reader action that opens one of the artists of a track.
  ///
  /// In en, this message translates to:
  /// **'Go to artist {name}'**
  String trackGoToArtistNamed(String name);

  /// Button that shows every item of a section of an artist page.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get catalogShowMore;

  /// Button that folds a section of an artist page back to its first items.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get catalogShowLess;

  /// Title of the section with the artist's description.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get artistAboutTitle;

  /// Button that unfolds the whole artist description.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get catalogReadMore;

  /// Button that folds the artist description back to 4 lines.
  ///
  /// In en, this message translates to:
  /// **'Read less'**
  String get catalogReadLess;

  /// Tooltip and screen reader label of the home page button that opens the library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryOpenButton;

  /// Title of the library page.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// Tooltip and screen reader label of the library page button that syncs the library with the account now.
  ///
  /// In en, this message translates to:
  /// **'Sync library'**
  String get librarySyncButton;

  /// Tooltip and screen reader label of the album and artist page button that saves the album or artist to the library; announced as selected once saved.
  ///
  /// In en, this message translates to:
  /// **'Save to library'**
  String get librarySaveButton;

  /// Library page tab listing the albums saved on this device.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get libraryAlbumsTab;

  /// Library page tab listing the artists saved on this device.
  ///
  /// In en, this message translates to:
  /// **'Artists'**
  String get libraryArtistsTab;

  /// Shown in the library Albums tab when no album is saved.
  ///
  /// In en, this message translates to:
  /// **'No saved albums yet. Save one from its page.'**
  String get libraryNoAlbums;

  /// Shown in the library Artists tab when no artist is saved.
  ///
  /// In en, this message translates to:
  /// **'No saved artists yet. Save one from their page.'**
  String get libraryNoArtists;

  /// Menu entry of a saved album or artist in the library that removes it from the library.
  ///
  /// In en, this message translates to:
  /// **'Remove from library'**
  String get libraryRemoveSaved;

  /// Label of the text field above the library tabs that keeps only the items whose title or artist contain its words.
  ///
  /// In en, this message translates to:
  /// **'Filter the library'**
  String get libraryFilterLabel;

  /// Tooltip of the button that opens the sort menu of the current library tab, with the current order.
  ///
  /// In en, this message translates to:
  /// **'Sort: {order}'**
  String librarySortButton(String order);

  /// Library sort order: latest added or saved first.
  ///
  /// In en, this message translates to:
  /// **'Most recent'**
  String get librarySortRecent;

  /// Library sort order: alphabetical by title.
  ///
  /// In en, this message translates to:
  /// **'Title, A to Z'**
  String get librarySortTitle;

  /// Library sort order: alphabetical by artist, then by title.
  ///
  /// In en, this message translates to:
  /// **'Artist, A to Z'**
  String get librarySortCreator;

  /// Shown in a library tab when the filter hides every item.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”.'**
  String libraryNoMatch(String query);

  /// Library tab listing the account playlists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get libraryPlaylistsTab;

  /// Shown and announced while the library is being synced with the account.
  ///
  /// In en, this message translates to:
  /// **'Syncing your library…'**
  String get librarySyncing;

  /// Shown under the library bar after a successful sync. {date} is the date and time of the sync.
  ///
  /// In en, this message translates to:
  /// **'Synced on {date}'**
  String librarySyncedAt(String date);

  /// Shown and announced when the library can't be synced without a network; the library kept on the device is shown. {date} is the date and time of its last sync.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Library as of {date}.'**
  String libraryOfflineSince(String date);

  /// Shown and announced when the library sync failed for another reason; the library kept on the device is shown. {date} is the date and time of its last sync.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync. Library as of {date}.'**
  String libraryStaleSince(String date);

  /// Shown when the library was never synced on this device and there is no network.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Your library will appear once you\'re back online.'**
  String get libraryFirstSyncOffline;

  /// Shown when the library was never synced on this device and the sync failed.
  ///
  /// In en, this message translates to:
  /// **'Your library couldn\'t be loaded. Try again.'**
  String get libraryFirstSyncFailed;

  /// Shown in the playlists tab when the account has no playlist.
  ///
  /// In en, this message translates to:
  /// **'No playlists yet.'**
  String get libraryNoPlaylists;

  /// Shown in the liked songs tab when the account has liked no music.
  ///
  /// In en, this message translates to:
  /// **'No liked songs yet.'**
  String get libraryNoLikedTracks;

  /// Number of tracks of a playlist, in the library.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tracks} =1{1 track} other{{count} tracks}}'**
  String libraryTrackCount(int count);

  /// Visibility of a playlist that anyone can find.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get libraryVisibilityPublic;

  /// Visibility of a playlist that only people with its link can see.
  ///
  /// In en, this message translates to:
  /// **'Unlisted'**
  String get libraryVisibilityUnlisted;

  /// Visibility of a playlist that only its owner can see.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get libraryVisibilityPrivate;

  /// Tooltip and label of the button that syncs the open playlist with the account.
  ///
  /// In en, this message translates to:
  /// **'Sync playlist'**
  String get playlistSyncButton;

  /// Shown and announced while the open playlist syncs; also the label of the spinner before its first sync.
  ///
  /// In en, this message translates to:
  /// **'Syncing the playlist…'**
  String get playlistSyncing;

  /// Shown and announced when the playlist can't be synced without a network; the playlist kept on the device is shown. {date} is the date and time of its last sync.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Playlist as of {date}.'**
  String playlistOfflineSince(String date);

  /// Shown and announced when the playlist sync failed for another reason; the playlist kept on the device is shown. {date} is the date and time of its last sync.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync. Playlist as of {date}.'**
  String playlistStaleSince(String date);

  /// Shown when a playlist never opened on this device can't be loaded without a network.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. This playlist will appear once you\'re back online.'**
  String get playlistFirstSyncOffline;

  /// Shown when a playlist never opened on this device couldn't be loaded for another reason.
  ///
  /// In en, this message translates to:
  /// **'This playlist couldn\'t be loaded. Try again.'**
  String get playlistFirstSyncFailed;

  /// Shown when the playlist was deleted from the account or can no longer be seen; no retry is offered.
  ///
  /// In en, this message translates to:
  /// **'This playlist no longer exists.'**
  String get playlistNotFound;

  /// Shown on the page of a playlist without any playable track.
  ///
  /// In en, this message translates to:
  /// **'This playlist has no tracks.'**
  String get playlistNoTracks;

  /// Button that plays the open playlist from its first track.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playlistPlayButton;

  /// Toggle button: when on, the playlist's Play button plays it in a random order. Saved for each playlist; its on/off state is read separately.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get playlistShuffleButton;

  /// Banner shown, and announced, while the server can't be reached: says what still works.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Only what\'s kept on this device is available.'**
  String get offlineBanner;

  /// Screen reader announcement when the server can be reached again and the offline banner goes away.
  ///
  /// In en, this message translates to:
  /// **'Back online'**
  String get offlineBackOnline;

  /// Title of the page listing the changes made on the device and not sent to the account yet.
  ///
  /// In en, this message translates to:
  /// **'Changes to sync'**
  String get pendingChangesTitle;

  /// Bar above the mini player, and page summary: changes made on the device not sent yet. Opens the list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting to sync} other{{count} changes waiting to sync}}'**
  String pendingChangesWaiting(int count);

  /// Bar above the mini player, and page summary: changes the account refused. Opens the list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change could not be synced} other{{count} changes could not be synced}}'**
  String pendingChangesFailed(int count);

  /// Shown on the changes page when no change waits.
  ///
  /// In en, this message translates to:
  /// **'Everything is synced.'**
  String get pendingChangesEmpty;

  /// Shown on the changes page while offline, above the waiting changes.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. They will be sent once you\'re back online.'**
  String get pendingChangesOfflineHint;

  /// A waiting change: liking the track {title}.
  ///
  /// In en, this message translates to:
  /// **'Like “{title}”'**
  String pendingChangeLike(String title);

  /// A waiting change: no longer liking the track {title}.
  ///
  /// In en, this message translates to:
  /// **'Remove “{title}” from liked songs'**
  String pendingChangeUnlike(String title);

  /// A waiting change the app can no longer describe.
  ///
  /// In en, this message translates to:
  /// **'Change that can\'t be read'**
  String get pendingChangeUnknown;

  /// Status of a change not sent yet.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be sent'**
  String get pendingChangeWaitingStatus;

  /// Status of a change whose last send failed for now; {time} is the time of the next try.
  ///
  /// In en, this message translates to:
  /// **'Next try at {time}'**
  String pendingChangeRetryAt(String time);

  /// Status of a change the account refused for good.
  ///
  /// In en, this message translates to:
  /// **'Refused by your account: not synced'**
  String get pendingChangeFailedStatus;

  /// Button that sends a refused change again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get pendingChangeRetry;

  /// Button that forgets a refused change; the account keeps its own version.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get pendingChangeForget;

  /// Message after a refused change is forgotten.
  ///
  /// In en, this message translates to:
  /// **'Change forgotten. Your account keeps its version.'**
  String get pendingChangeForgotten;

  /// Label of the playlist name field, in the create and edit form.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get playlistFormName;

  /// Label of the playlist description field.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get playlistFormDescription;

  /// Heading of the playlist visibility choices.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get playlistFormVisibility;

  /// Explains the Public visibility of a playlist.
  ///
  /// In en, this message translates to:
  /// **'Anyone can find and play it'**
  String get playlistFormPublicDetail;

  /// Explains the Unlisted visibility of a playlist.
  ///
  /// In en, this message translates to:
  /// **'Only people with its link can see it'**
  String get playlistFormUnlistedDetail;

  /// Explains the Private visibility of a playlist.
  ///
  /// In en, this message translates to:
  /// **'Only you can see it'**
  String get playlistFormPrivateDetail;

  /// Heading of the playlist image field.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get playlistFormImage;

  /// Screen reader label of the preview of a newly chosen playlist image.
  ///
  /// In en, this message translates to:
  /// **'Chosen image of the playlist'**
  String get playlistFormImagePreview;

  /// Button that opens the picker to choose a playlist image.
  ///
  /// In en, this message translates to:
  /// **'Choose an image'**
  String get playlistFormChooseImage;

  /// Button that drops the newly chosen image, keeping the playlist's current one.
  ///
  /// In en, this message translates to:
  /// **'Remove the chosen image'**
  String get playlistFormRemoveImage;

  /// Submit button of the form when creating a playlist.
  ///
  /// In en, this message translates to:
  /// **'Create the playlist'**
  String get playlistFormCreate;

  /// Submit button of the form when editing a playlist.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get playlistFormSave;

  /// Error when the playlist name is empty.
  ///
  /// In en, this message translates to:
  /// **'Give the playlist a name.'**
  String get playlistTitleEmpty;

  /// Error when the playlist name is longer than YouTube allows.
  ///
  /// In en, this message translates to:
  /// **'150 characters at most.'**
  String get playlistTitleTooLong;

  /// Error when the playlist description is longer than YouTube allows.
  ///
  /// In en, this message translates to:
  /// **'5,000 characters at most.'**
  String get playlistDescriptionTooLong;

  /// Error when the playlist name or description contains an HTML tag, which YouTube refuses.
  ///
  /// In en, this message translates to:
  /// **'HTML tags are not allowed.'**
  String get playlistHtmlTag;

  /// Error when the chosen playlist image is neither PNG nor JPEG.
  ///
  /// In en, this message translates to:
  /// **'Choose a PNG or JPEG image.'**
  String get playlistImageFormat;

  /// Error when the chosen playlist image file is too large.
  ///
  /// In en, this message translates to:
  /// **'Choose an image of 2 MB at most.'**
  String get playlistImageTooLarge;

  /// Error when the chosen playlist image is not square.
  ///
  /// In en, this message translates to:
  /// **'Choose a square image.'**
  String get playlistImageNotSquare;

  /// Button that closes a dialog without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get dialogClose;

  /// Button of the library that opens the dialog to create a playlist.
  ///
  /// In en, this message translates to:
  /// **'Create a playlist'**
  String get libraryCreatePlaylist;

  /// Title of the dialog that creates a playlist.
  ///
  /// In en, this message translates to:
  /// **'New playlist'**
  String get playlistCreateTitle;

  /// Detail of a playlist created on this device and not yet sent to the account.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get libraryPlaylistNotSynced;

  /// A waiting change: creating the playlist {title}.
  ///
  /// In en, this message translates to:
  /// **'Create the playlist “{title}”'**
  String pendingChangeCreatePlaylist(String title);

  /// Said by screen readers once a playlist is created on this device.
  ///
  /// In en, this message translates to:
  /// **'Playlist “{title}” created. It will be synced as soon as possible.'**
  String playlistCreatedAnnouncement(String title);

  /// Title of the dialog where the image of a playlist is cut to a square.
  ///
  /// In en, this message translates to:
  /// **'Crop the image'**
  String get playlistCropTitle;

  /// Screen reader label of the square area showing the part of the image that is kept.
  ///
  /// In en, this message translates to:
  /// **'Image to crop. Drag it to move it; pinch or scroll to zoom.'**
  String get playlistCropArea;

  /// Button that moves the image left inside the crop area.
  ///
  /// In en, this message translates to:
  /// **'Move the image left'**
  String get playlistCropMoveLeft;

  /// Button that moves the image right inside the crop area.
  ///
  /// In en, this message translates to:
  /// **'Move the image right'**
  String get playlistCropMoveRight;

  /// Button that moves the image up inside the crop area.
  ///
  /// In en, this message translates to:
  /// **'Move the image up'**
  String get playlistCropMoveUp;

  /// Button that moves the image down inside the crop area.
  ///
  /// In en, this message translates to:
  /// **'Move the image down'**
  String get playlistCropMoveDown;

  /// Button that zooms into the image being cropped.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get playlistCropZoomIn;

  /// Button that zooms out of the image being cropped.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get playlistCropZoomOut;

  /// Button that keeps the square shown as the image of the playlist.
  ///
  /// In en, this message translates to:
  /// **'Use this image'**
  String get playlistCropConfirm;

  /// Menu action that opens the dialog to edit a playlist.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get playlistEditAction;

  /// Title of the dialog that edits a playlist.
  ///
  /// In en, this message translates to:
  /// **'Edit the playlist'**
  String get playlistEditTitle;

  /// Message shown once a playlist is edited on this device.
  ///
  /// In en, this message translates to:
  /// **'Playlist “{title}” saved.'**
  String playlistEditedMessage(String title);

  /// Menu action and confirmation button that delete a playlist.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get playlistDeleteAction;

  /// Title of the confirmation asked before deleting a playlist.
  ///
  /// In en, this message translates to:
  /// **'Delete this playlist?'**
  String get playlistDeleteTitle;

  /// Confirmation asked before deleting a playlist.
  ///
  /// In en, this message translates to:
  /// **'“{title}” will be deleted from your YouTube account, on all your devices. This can\'t be undone.'**
  String playlistDeleteMessage(String title);

  /// Message shown once a playlist is deleted on this device.
  ///
  /// In en, this message translates to:
  /// **'Playlist “{title}” deleted.'**
  String playlistDeletedMessage(String title);

  /// A change waiting to be sent: a playlist edited on this device.
  ///
  /// In en, this message translates to:
  /// **'Edit the playlist “{title}”'**
  String pendingChangeUpdatePlaylist(String title);

  /// A change waiting to be sent: a playlist deleted on this device.
  ///
  /// In en, this message translates to:
  /// **'Delete the playlist “{title}”'**
  String pendingChangeDeletePlaylist(String title);

  /// Track action, and title of the dialog it opens to choose one of the account's playlists.
  ///
  /// In en, this message translates to:
  /// **'Add to a playlist'**
  String get trackAddToPlaylist;

  /// Below “No playlists yet.” in the dialog that adds a track to a playlist.
  ///
  /// In en, this message translates to:
  /// **'Create one from your library.'**
  String get playlistChoiceNone;

  /// Message shown once a track is added to a playlist on this device.
  ///
  /// In en, this message translates to:
  /// **'“{track}” added to “{playlist}”.'**
  String playlistTrackAdded(String track, String playlist);

  /// Message shown when the chosen playlist already has the track: nothing is added.
  ///
  /// In en, this message translates to:
  /// **'“{track}” is already in “{playlist}”.'**
  String playlistTrackAlreadyThere(String track, String playlist);

  /// A change waiting to be sent: a track added to a playlist on this device.
  ///
  /// In en, this message translates to:
  /// **'Add “{track}” to “{playlist}”'**
  String pendingChangeAddToPlaylist(String track, String playlist);

  /// Track action on a playlist page: takes the track out of the playlist.
  ///
  /// In en, this message translates to:
  /// **'Remove from the playlist'**
  String get playlistRemoveTrack;

  /// Message shown once a track is taken out of a playlist on this device.
  ///
  /// In en, this message translates to:
  /// **'“{track}” removed from “{playlist}”.'**
  String playlistTrackRemoved(String track, String playlist);

  /// Announced to screen readers once a track is moved in a playlist.
  ///
  /// In en, this message translates to:
  /// **'“{track}” is now number {position} of {total}.'**
  String playlistTrackMoved(String track, int position, int total);

  /// A change waiting to be sent: a track taken out of a playlist on this device.
  ///
  /// In en, this message translates to:
  /// **'Remove “{track}” from “{playlist}”'**
  String pendingChangeRemoveFromPlaylist(String track, String playlist);

  /// A change waiting to be sent: a track moved in a playlist on this device.
  ///
  /// In en, this message translates to:
  /// **'Move “{track}” in “{playlist}”'**
  String pendingChangeMoveInPlaylist(String track, String playlist);

  /// Button that opens the editing mode of a playlist: select, move and remove its tracks.
  ///
  /// In en, this message translates to:
  /// **'Edit tracks'**
  String get playlistArrangeAction;

  /// Number of tracks selected while editing the tracks of a playlist; announced when it changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No track selected} =1{1 track selected} other{{count} tracks selected}}'**
  String playlistSelectedCount(int count);

  /// Button that keeps the tracks moved and removed, and closes the editing mode.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get playlistArrangeSave;

  /// Button that takes the selected tracks out of the playlist, after a confirmation.
  ///
  /// In en, this message translates to:
  /// **'Remove selection'**
  String get playlistRemoveSelection;

  /// Label of the bin at the end of a track, while editing a playlist.
  ///
  /// In en, this message translates to:
  /// **'Remove “{track}”'**
  String playlistRemoveOne(String track);

  /// Title of the confirmation asked before taking tracks out of a playlist.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Remove this track?} other{Remove {count} tracks?}}'**
  String playlistRemoveTitle(int count);

  /// Confirmation asked before taking tracks out of a playlist: nothing is done until the changes are saved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{It will leave the playlist once you save.} other{They will leave the playlist once you save.}}'**
  String playlistRemoveMessage(int count);

  /// Button that confirms taking tracks out of a playlist.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get playlistRemoveConfirm;

  /// Tooltip and label of the menu with the other actions on the selected tracks.
  ///
  /// In en, this message translates to:
  /// **'More actions for the selection'**
  String get playlistSelectionActions;

  /// Menu action that selects every track of the playlist being edited.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get playlistSelectAll;

  /// Menu action that likes the selected tracks.
  ///
  /// In en, this message translates to:
  /// **'Like all'**
  String get playlistLikeSelection;

  /// Menu action that unlikes the selected tracks.
  ///
  /// In en, this message translates to:
  /// **'Unlike all'**
  String get playlistUnlikeSelection;

  /// Shown and announced once the selected tracks are liked.
  ///
  /// In en, this message translates to:
  /// **'Tracks liked.'**
  String get playlistSelectionLiked;

  /// Shown and announced once the selected tracks are unliked.
  ///
  /// In en, this message translates to:
  /// **'Tracks no longer liked.'**
  String get playlistSelectionUnliked;

  /// Menu action and title of the dialog that adds the selected tracks to one or more playlists.
  ///
  /// In en, this message translates to:
  /// **'Add to playlists'**
  String get playlistAddSelection;

  /// Button that adds the selected tracks to the ticked playlists.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get playlistAddConfirm;

  /// Shown and announced once the selected tracks are added to playlists. {playlists} lists their names.
  ///
  /// In en, this message translates to:
  /// **'Added to {playlists}.'**
  String playlistSelectionAdded(String playlists);

  /// Shown and announced when the chosen playlists already have all the selected tracks. {playlists} lists their names.
  ///
  /// In en, this message translates to:
  /// **'Already in {playlists}.'**
  String playlistSelectionAlreadyThere(String playlists);

  /// Title of the confirmation asked when going back with tracks moved or removed but not saved.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get playlistDiscardTitle;

  /// Confirmation asked when going back with unsaved changes to a playlist.
  ///
  /// In en, this message translates to:
  /// **'The tracks you moved or removed will go back to their place.'**
  String get playlistDiscardMessage;

  /// Button that confirms dropping the unsaved changes to a playlist.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get playlistDiscardConfirm;

  /// Action of a track menu that keeps its audio on the device to play it offline.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get trackDownload;

  /// Action of a track menu that stops its download, not finished yet.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get trackDownloadCancel;

  /// Action of a track menu that deletes its audio from the device.
  ///
  /// In en, this message translates to:
  /// **'Remove download'**
  String get trackDownloadRemove;

  /// Confirms that tracks were added to the downloads.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track to download} other{{count} tracks to download}}'**
  String downloadsStarted(int count);

  /// Confirms that downloaded tracks were deleted from the device, or their download canceled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 download removed} other{{count} downloads removed}}'**
  String downloadsRemoved(int count);

  /// Shown when downloading is asked for without a connection.
  ///
  /// In en, this message translates to:
  /// **'You are offline: downloading needs a connection.'**
  String get downloadOffline;

  /// Explains on the web why tracks cannot be downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloads are not available in the browser. Use the app on a phone or computer to listen offline.'**
  String get downloadUnsupported;

  /// Shown when downloading is asked for before the encrypted space of the account is open.
  ///
  /// In en, this message translates to:
  /// **'Your account’s space on this device is not open. Try again in a moment.'**
  String get downloadUnavailable;

  /// Read by screen readers for the icon of a track kept on the device.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloadStatusDone;

  /// Read by screen readers for the icon of a track whose download has not started.
  ///
  /// In en, this message translates to:
  /// **'Waiting to download'**
  String get downloadStatusWaiting;

  /// Read by screen readers for the progress ring of a track being downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloading, {percent}%'**
  String downloadStatusProgress(int percent);

  /// Read by screen readers for the icon of a track that could not be downloaded.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadStatusFailed;

  /// Button that downloads every track of an album or a playlist.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadAllButton;

  /// Button that stops the download of an album or a playlist, with the number of tracks already downloaded.
  ///
  /// In en, this message translates to:
  /// **'Cancel download ({done}/{total})'**
  String downloadAllCancel(int done, int total);

  /// Button that deletes the downloaded tracks of an album or a playlist from the device.
  ///
  /// In en, this message translates to:
  /// **'Remove downloads'**
  String get downloadAllRemove;

  /// Asks to confirm deleting the downloaded tracks of an album or a playlist.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track} other{{count} tracks}} of “{title}” will no longer play offline.'**
  String downloadAllRemoveMessage(int count, String title);

  /// Library tab listing the tracks kept on the device.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get libraryDownloadsTab;

  /// Shown in the downloads tab when nothing is downloaded.
  ///
  /// In en, this message translates to:
  /// **'No downloads yet. Choose “Download” in the menu of a track, or on an album or playlist page.'**
  String get libraryNoDownloads;

  /// Settings section on how tracks are downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get settingsDownloadsTitle;

  /// Switch: downloads wait for a network that does not count against the data plan.
  ///
  /// In en, this message translates to:
  /// **'Download on Wi-Fi only'**
  String get settingsDownloadWifiOnly;

  /// Detail under the Wi-Fi only switch.
  ///
  /// In en, this message translates to:
  /// **'Downloads wait for Wi-Fi or Ethernet, to spare your mobile data.'**
  String get settingsDownloadWifiOnlyDetail;

  /// Title of the quality choices for downloaded tracks.
  ///
  /// In en, this message translates to:
  /// **'Download quality'**
  String get settingsDownloadQuality;

  /// Switch in the download settings: keeps the lyrics of each downloaded song.
  ///
  /// In en, this message translates to:
  /// **'Download lyrics with songs'**
  String get settingsDownloadLyrics;

  /// Detail under the switch that downloads lyrics with songs.
  ///
  /// In en, this message translates to:
  /// **'To read them without a network. Lyrics already downloaded stay with their songs.'**
  String get settingsDownloadLyricsDetail;

  /// Detail under the download quality title.
  ///
  /// In en, this message translates to:
  /// **'Applies to the next downloads, on any network.'**
  String get settingsDownloadQualityDetail;

  /// Screen reader name of the icon of a track refused because the downloads storage limit is reached.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded: storage limit reached'**
  String get downloadStatusNoRoom;

  /// Space taken on the device by the downloads of the account, without a limit.
  ///
  /// In en, this message translates to:
  /// **'{size} used'**
  String downloadStorageUsed(String size);

  /// Space taken on the device by the downloads of the account, and the chosen limit.
  ///
  /// In en, this message translates to:
  /// **'{size} used of {limit}'**
  String downloadStorageUsedOf(String size, String limit);

  /// On the downloads page, when the storage limit refused tracks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track does} other{{count} tracks do}} not fit under the storage limit. Raise it in the settings or remove downloads, then download again.'**
  String downloadsNoRoom(int count);

  /// Button of the downloads page, title and confirm button of its dialog.
  ///
  /// In en, this message translates to:
  /// **'Remove all downloads'**
  String get downloadsRemoveAll;

  /// Confirmation before removing every download of the account.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track} other{{count} tracks}} will be removed from this device, downloads in progress included. Your library does not change.'**
  String downloadsRemoveAllMessage(int count);

  /// Settings row showing the space used; opens the downloads page.
  ///
  /// In en, this message translates to:
  /// **'Storage used by downloads'**
  String get settingsDownloadStorage;

  /// Title of the choices of the space downloads may take.
  ///
  /// In en, this message translates to:
  /// **'Storage limit'**
  String get settingsDownloadQuota;

  /// Detail under the storage limit choices.
  ///
  /// In en, this message translates to:
  /// **'Once the limit is reached, a new download replaces the ones you played least recently.'**
  String get settingsDownloadQuotaDetail;

  /// Choice: downloads may take any space.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get settingsDownloadQuotaNone;

  /// Title of the dialog shown when the chosen limit removes downloads.
  ///
  /// In en, this message translates to:
  /// **'Lower the storage limit?'**
  String get settingsDownloadQuotaLower;

  /// Message of the dialog shown when the chosen limit removes downloads.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 download} other{{count} downloads}} will be removed from this device, starting with the least recently played.'**
  String settingsDownloadQuotaLowerMessage(int count);

  /// Confirm button of the dialog shown when the chosen limit removes downloads.
  ///
  /// In en, this message translates to:
  /// **'Lower and remove'**
  String get settingsDownloadQuotaLowerConfirm;

  /// Section of the downloads page: tracks waiting or being downloaded.
  ///
  /// In en, this message translates to:
  /// **'In progress ({count})'**
  String downloadsSectionActive(int count);

  /// Section of the downloads page: downloads that failed, to ask again.
  ///
  /// In en, this message translates to:
  /// **'Failed ({count})'**
  String downloadsSectionFailed(int count);

  /// Section of the downloads page: tracks kept on the device.
  ///
  /// In en, this message translates to:
  /// **'Downloaded ({count})'**
  String downloadsSectionDone(int count);

  /// Name of the system notification channel that shows download progress.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloadNoticeChannel;

  /// Title of the download progress notification.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Downloading 1 track} other{Downloading {count} tracks}}'**
  String downloadNoticeRunning(int count);

  /// Body of the download progress notification: tracks finished, tracks asked for, percent received.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} · {percent}%'**
  String downloadNoticeProgress(int done, int total, int percent);

  /// Title of the notification once every track asked for is done.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No track downloaded} =1{1 track downloaded} other{{count} tracks downloaded}}'**
  String downloadNoticeDone(int count);

  /// Body of the finished downloads notification when none failed.
  ///
  /// In en, this message translates to:
  /// **'Ready to play offline.'**
  String get downloadNoticeReady;

  /// Body of the finished downloads notification when some failed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 failed: touch to see it.} other{{count} failed: touch to see them.}}'**
  String downloadNoticeFailed(int count);

  /// Number of results of a search made on the device while offline, shown above the list and announced to screen readers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results on this device} =1{1 result on this device} other{{count} results on this device}}'**
  String searchLocalResultCount(int count);

  /// Shown above the results of a search made on the device while offline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline: only your library and downloads are searched.'**
  String get searchLocalNotice;

  /// Hint shown when a search made on the device while offline finds nothing.
  ///
  /// In en, this message translates to:
  /// **'The whole catalogue will be searched once you are back online.'**
  String get searchLocalNoResultHint;

  /// Name of the automatic playlist of the liked songs of the account, at the top of the playlists and on its page.
  ///
  /// In en, this message translates to:
  /// **'Liked songs'**
  String get likedPlaylistTitle;

  /// Shown instead of the visibility of the liked songs playlist: the app fills it, it cannot be edited.
  ///
  /// In en, this message translates to:
  /// **'Automatic playlist'**
  String get likedPlaylistKind;

  /// Heading of the page shown once per account, before its first use: what is kept on the device.
  ///
  /// In en, this message translates to:
  /// **'Your data stay on this device'**
  String get listeningNoticeTitle;

  /// First paragraph of that page: where the data are kept and who receives some.
  ///
  /// In en, this message translates to:
  /// **'Your library, your recent searches and your downloads are kept here, encrypted, in a space of your account only. The project\'s server keeps none of it. Google only receives what it takes to use your account and play the music.'**
  String get listeningNoticeDevice;

  /// Second heading of that page: the question the user must answer.
  ///
  /// In en, this message translates to:
  /// **'Would you like a listening history?'**
  String get listeningNoticeHistoryTitle;

  /// Second paragraph of that page: what is recorded, where, how long, and how to change it.
  ///
  /// In en, this message translates to:
  /// **'To work out your statistics, the app can note each track you play, its artists, when and for how long. This history stays on this device, by default for this year and the year before: it is sent neither to the project\'s server nor to YouTube. You can change your mind in the settings.'**
  String get listeningNoticeHistory;

  /// Button: accepts the listening history. Same importance as the refusal.
  ///
  /// In en, this message translates to:
  /// **'Record my history'**
  String get listeningNoticeAllow;

  /// Button: refuses the listening history.
  ///
  /// In en, this message translates to:
  /// **'Don\'t record'**
  String get listeningNoticeRefuse;

  /// Heading of the listening history section of the settings.
  ///
  /// In en, this message translates to:
  /// **'Listening history'**
  String get settingsListeningTitle;

  /// Switch: records what the account plays, on the device.
  ///
  /// In en, this message translates to:
  /// **'Record my listening history in the app'**
  String get settingsListeningRecord;

  /// Detail under the listening history switch.
  ///
  /// In en, this message translates to:
  /// **'For your statistics. It stays on this device, for this account.'**
  String get settingsListeningRecordDetail;

  /// Title of the dialog shown when turning the listening history off.
  ///
  /// In en, this message translates to:
  /// **'Stop recording?'**
  String get listeningStopTitle;

  /// Message of that dialog.
  ///
  /// In en, this message translates to:
  /// **'What you play from now on won\'t count in your statistics.'**
  String get listeningStopMessage;

  /// Button of that dialog: stops the recording.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get listeningStopConfirm;

  /// Checkbox of that dialog, unticked by default.
  ///
  /// In en, this message translates to:
  /// **'Also delete the history already recorded'**
  String get listeningStopErase;

  /// Detail under that checkbox.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get listeningStopEraseDetail;

  /// Message once the history is deleted.
  ///
  /// In en, this message translates to:
  /// **'Listening history deleted'**
  String get listeningErased;

  /// Error: stopping with deletion partly failed.
  ///
  /// In en, this message translates to:
  /// **'Recording is off, but part of your request failed. Try again in the settings.'**
  String get listeningEraseFailed;

  /// Error: the listening history choice applies but was not saved.
  ///
  /// In en, this message translates to:
  /// **'Your choice couldn\'t be saved: it applies until the app is closed or you sign out.'**
  String get listeningChoiceNotSaved;

  /// Settings action, and title of the dialog, that saves the listening history and statistics to a file.
  ///
  /// In en, this message translates to:
  /// **'Export my listening data'**
  String get listeningExportTitle;

  /// Explains the export action in the settings.
  ///
  /// In en, this message translates to:
  /// **'Your history and statistics, in a file you keep'**
  String get listeningExportDetail;

  /// Shown in the export dialog, above the choice of file.
  ///
  /// In en, this message translates to:
  /// **'You choose where to save the file. It isn\'t encrypted: anyone who can open it can read what you played.'**
  String get listeningExportWarning;

  /// Export choice: the whole history and the statistics, in JSON.
  ///
  /// In en, this message translates to:
  /// **'Everything (JSON)'**
  String get listeningExportJson;

  /// Explains the JSON export.
  ///
  /// In en, this message translates to:
  /// **'Complete, to keep or use in another app'**
  String get listeningExportJsonDetail;

  /// Export choice: one line per listen, in CSV.
  ///
  /// In en, this message translates to:
  /// **'History (CSV)'**
  String get listeningExportListens;

  /// Explains the CSV export of the history.
  ///
  /// In en, this message translates to:
  /// **'One line per listen, for a spreadsheet'**
  String get listeningExportListensDetail;

  /// Export choice: totals and rankings of each year, in CSV.
  ///
  /// In en, this message translates to:
  /// **'Statistics (CSV)'**
  String get listeningExportStats;

  /// Explains the CSV export of the statistics.
  ///
  /// In en, this message translates to:
  /// **'Minutes and rankings of each year, for a spreadsheet'**
  String get listeningExportStatsDetail;

  /// Shown once the exported file is saved.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get listeningExportSaved;

  /// Shown when the listening history is empty.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to export yet'**
  String get listeningExportEmpty;

  /// Shown when the exported file couldn't be saved.
  ///
  /// In en, this message translates to:
  /// **'The file couldn\'t be saved. Try again, or choose another place.'**
  String get listeningExportFailed;

  /// Settings action, and title of the page, listing the recorded listens.
  ///
  /// In en, this message translates to:
  /// **'My listens'**
  String get listeningHistoryTitle;

  /// Explains that action in the settings.
  ///
  /// In en, this message translates to:
  /// **'See what is recorded, delete a listen or a year'**
  String get listeningHistoryDetail;

  /// Shown when the chosen year has no recorded listen.
  ///
  /// In en, this message translates to:
  /// **'No listens recorded'**
  String get listeningHistoryEmpty;

  /// Error on the page of the recorded listens.
  ///
  /// In en, this message translates to:
  /// **'Your listens couldn\'t be read.'**
  String get listeningHistoryFailed;

  /// Screen reader label while the recorded listens load.
  ///
  /// In en, this message translates to:
  /// **'Loading your listens'**
  String get listeningHistoryLoading;

  /// Label of the button next to a listen: deletes it, after a confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete this listen'**
  String get listeningDeleteOne;

  /// Title of the dialog that confirms deleting one listen.
  ///
  /// In en, this message translates to:
  /// **'Delete this listen?'**
  String get listeningDeleteOneTitle;

  /// Message of that dialog: title of the track, date and time of the listen.
  ///
  /// In en, this message translates to:
  /// **'“{title}”, {moment}. It will no longer count in your statistics. This can\'t be undone.'**
  String listeningDeleteOneMessage(String title, String moment);

  /// Shown once one listen is deleted.
  ///
  /// In en, this message translates to:
  /// **'Listen deleted'**
  String get listeningOneDeleted;

  /// Button, and title of its dialog: deletes every listen of a year.
  ///
  /// In en, this message translates to:
  /// **'Delete the listens of {year}'**
  String listeningDeleteYear(String year);

  /// Message of that dialog.
  ///
  /// In en, this message translates to:
  /// **'Everything you played in {year} will leave your history and your statistics. This can\'t be undone.'**
  String listeningDeleteYearMessage(String year);

  /// Shown once the listens of a year are deleted.
  ///
  /// In en, this message translates to:
  /// **'Listens of {year} deleted'**
  String listeningYearDeleted(String year);

  /// Shown when listens couldn't be deleted.
  ///
  /// In en, this message translates to:
  /// **'The deletion failed. Try again.'**
  String get listeningDeleteFailed;

  /// Settings: heading of the choice of how long listens are kept.
  ///
  /// In en, this message translates to:
  /// **'How long to keep the history'**
  String get listeningRetentionTitle;

  /// Explains that choice.
  ///
  /// In en, this message translates to:
  /// **'Older listens are deleted from this device, with their statistics and retrospective. If you don\'t come back to this account, all its data on this device, downloads included, is deleted after 1, 2 or 5 years, depending on your choice.'**
  String get listeningRetentionDetail;

  /// Duration: the current calendar year.
  ///
  /// In en, this message translates to:
  /// **'This year only'**
  String get listeningRetentionOne;

  /// Duration: two calendar years, the default.
  ///
  /// In en, this message translates to:
  /// **'This year and the year before'**
  String get listeningRetentionTwo;

  /// Duration: five calendar years.
  ///
  /// In en, this message translates to:
  /// **'This year and the four before'**
  String get listeningRetentionFive;

  /// Title of the dialog before choosing a shorter duration.
  ///
  /// In en, this message translates to:
  /// **'Keep less history?'**
  String get listeningRetentionShorter;

  /// Message of that dialog: year is the first calendar year kept.
  ///
  /// In en, this message translates to:
  /// **'Any listens from before {year} will be deleted from this device, with their statistics and retrospective. This can\'t be undone.'**
  String listeningRetentionShorterMessage(String year);

  /// Error: the duration is unchanged.
  ///
  /// In en, this message translates to:
  /// **'Your choice couldn\'t be saved. Try again.'**
  String get listeningRetentionNotSaved;

  /// Error: the duration is saved, the deletion failed.
  ///
  /// In en, this message translates to:
  /// **'Your choice is saved, but the older listens couldn\'t be deleted yet: they will be the next time the app opens.'**
  String get listeningRetentionNotErased;

  /// Settings: heading of the data kept for accounts that are signed out.
  ///
  /// In en, this message translates to:
  /// **'Other sessions on this device'**
  String get otherSessionsTitle;

  /// Name of such a session: which account it is, is never shown.
  ///
  /// In en, this message translates to:
  /// **'Other session'**
  String get otherSession;

  /// Detail of such a session.
  ///
  /// In en, this message translates to:
  /// **'Last used on {date} · {size}'**
  String otherSessionDetail(String date, String size);

  /// Label of the delete button of such a session.
  ///
  /// In en, this message translates to:
  /// **'Delete the data of the session last used on {date}'**
  String otherSessionDelete(String date);

  /// Title of the dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete this session\'s data?'**
  String get otherSessionDeleteTitle;

  /// Message of that dialog.
  ///
  /// In en, this message translates to:
  /// **'Its history, statistics, downloads and any changes not sent yet will be deleted from this device, whoever they belong to. The YouTube account itself is not touched. This can\'t be undone.'**
  String get otherSessionDeleteMessage;

  /// Message once deleted.
  ///
  /// In en, this message translates to:
  /// **'Session data deleted'**
  String get otherSessionDeleted;

  /// Settings action, and title of its dialog: deletes the history already recorded.
  ///
  /// In en, this message translates to:
  /// **'Delete the recorded history'**
  String get listeningEraseTitle;

  /// Message of that dialog.
  ///
  /// In en, this message translates to:
  /// **'Everything kept on this device about what this account played will be deleted. This can\'t be undone.'**
  String get listeningEraseMessage;

  /// Button of that dialog: deletes the history.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get listeningEraseConfirm;

  /// Title of the listening statistics page.
  ///
  /// In en, this message translates to:
  /// **'My statistics'**
  String get statsTitle;

  /// Heading: the calendar year the statistics are about.
  ///
  /// In en, this message translates to:
  /// **'My statistics of {year}'**
  String statsYearTitle(String year);

  /// Total of the year, in whole minutes, shown large.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute listened} other{{count} minutes listened}}'**
  String statsMinutes(int count);

  /// Date of the first known listen: nothing is known before it.
  ///
  /// In en, this message translates to:
  /// **'Recorded since {date}'**
  String statsSince(DateTime date);

  /// Note under the total when the listening history is off.
  ///
  /// In en, this message translates to:
  /// **'Recording is off: what you play now doesn\'t count.'**
  String get statsRecordingOff;

  /// Heading of the ranking of the 5 most listened artists.
  ///
  /// In en, this message translates to:
  /// **'Top artists'**
  String get statsTopArtists;

  /// Heading of the ranking of the 5 most played tracks.
  ///
  /// In en, this message translates to:
  /// **'Top tracks'**
  String get statsTopTracks;

  /// Time spent listening to an artist, in whole minutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Less than a minute} other{{count} min}}'**
  String statsArtistMinutes(int count);

  /// Number of plays of a track that count (30 seconds or more).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 play} other{{count} plays}}'**
  String statsTrackPlays(int count);

  /// Shown instead of the ranking of the tracks when none qualifies yet.
  ///
  /// In en, this message translates to:
  /// **'A track is ranked after 30 seconds of listening.'**
  String get statsNoTopTracks;

  /// Empty state of the statistics page.
  ///
  /// In en, this message translates to:
  /// **'Nothing listened to this year yet'**
  String get statsEmptyTitle;

  /// Detail of that empty state.
  ///
  /// In en, this message translates to:
  /// **'Play a track: your statistics will show up here.'**
  String get statsEmptyDetail;

  /// Empty state when the user refused the listening history.
  ///
  /// In en, this message translates to:
  /// **'The listening history is off'**
  String get statsOffTitle;

  /// Detail of that state.
  ///
  /// In en, this message translates to:
  /// **'Turn it on in the settings to get statistics. It stays on this device.'**
  String get statsOffDetail;

  /// Button of that state.
  ///
  /// In en, this message translates to:
  /// **'Open the settings'**
  String get statsOpenSettings;

  /// Shown on the web, or when the local data could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Statistics are not available here: nothing is kept on this device.'**
  String get statsUnavailable;

  /// Error when reading the listening history fails; a retry button follows.
  ///
  /// In en, this message translates to:
  /// **'Your statistics couldn\'t be read.'**
  String get statsFailed;

  /// Screen reader label of the progress indicator.
  ///
  /// In en, this message translates to:
  /// **'Working out your statistics'**
  String get statsLoading;

  /// Button at the very bottom of the settings: opens the listening statistics, reachable from there only.
  ///
  /// In en, this message translates to:
  /// **'See the statistics'**
  String get settingsOpenStats;

  /// Screen reader label of the row of years to choose from on the statistics page.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get statsYearChoice;

  /// Title of the yearly retrospective page, and button that opens it from the statistics.
  ///
  /// In en, this message translates to:
  /// **'My year in music'**
  String get retrospectiveTitle;

  /// Heading of the first and last retrospective cards.
  ///
  /// In en, this message translates to:
  /// **'My {year} in music'**
  String retrospectiveYearTitle(String year);

  /// Shown when the retrospective of a year is opened before December.
  ///
  /// In en, this message translates to:
  /// **'The {year} retrospective will be available from December 1, {year}.'**
  String retrospectiveTooSoon(String year);

  /// Shown when no listening of the year is kept on the device.
  ///
  /// In en, this message translates to:
  /// **'No listening kept for {year}'**
  String retrospectiveEmpty(String year);

  /// On the top artists card, when no track credits an artist.
  ///
  /// In en, this message translates to:
  /// **'The artists of your tracks are not known.'**
  String get retrospectiveNoArtists;

  /// Line of a ranking on the last card: rank, then artist name or track title.
  ///
  /// In en, this message translates to:
  /// **'{rank}. {name}'**
  String retrospectiveRank(int rank, String name);

  /// Button: previous retrospective card.
  ///
  /// In en, this message translates to:
  /// **'Previous card'**
  String get retrospectivePrevious;

  /// Button: next retrospective card.
  ///
  /// In en, this message translates to:
  /// **'Next card'**
  String get retrospectiveNext;

  /// Position among the retrospective cards.
  ///
  /// In en, this message translates to:
  /// **'{card} of {total}'**
  String retrospectivePosition(int card, int total);

  /// Position among the retrospective cards, announced by screen readers with the title of the card.
  ///
  /// In en, this message translates to:
  /// **'Card {card} of {total}: {title}'**
  String retrospectivePositionLabel(int card, int total, String title);

  /// Full player: title of the lyrics panel, and the button that opens or closes it.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get lyricsTitle;

  /// Read by screen readers while the lyrics load.
  ///
  /// In en, this message translates to:
  /// **'Loading the lyrics'**
  String get lyricsLoading;

  /// Lyrics panel: YouTube Music has no lyrics for the playing track.
  ///
  /// In en, this message translates to:
  /// **'No lyrics for this track.'**
  String get lyricsNone;

  /// Lyrics panel, without a network.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Lyrics need a connection.'**
  String get lyricsOffline;

  /// Lyrics panel: the session was refused.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again to read the lyrics.'**
  String get lyricsSignedOut;

  /// Lyrics panel: unexpected failure.
  ///
  /// In en, this message translates to:
  /// **'The lyrics could not be loaded. Try again.'**
  String get lyricsUnexpected;

  /// Lyrics panel: switch that scrolls the timed lyrics with the music.
  ///
  /// In en, this message translates to:
  /// **'Follow the music'**
  String get lyricsFollow;

  /// Read by screen readers on a lyrics line, after 'double tap to': moves the music to that line.
  ///
  /// In en, this message translates to:
  /// **'play from here'**
  String get lyricsPlayFromHere;

  /// Action on a track or an artist: plays similar tracks.
  ///
  /// In en, this message translates to:
  /// **'Start radio'**
  String get radioStart;

  /// Shown while the radio of a track or an artist is being prepared.
  ///
  /// In en, this message translates to:
  /// **'Starting a radio from {name}…'**
  String radioStarting(String name);

  /// Shown when a radio is asked for without a connection.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Starting a radio needs a connection.'**
  String get radioOffline;

  /// Shown when YouTube Music has no radio for this track or artist.
  ///
  /// In en, this message translates to:
  /// **'There is no radio for {name}.'**
  String radioNone(String name);

  /// Shown when the session was refused while asking for a radio.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again to start a radio.'**
  String get radioSignedOut;

  /// Shown when a radio fails for an unexpected reason.
  ///
  /// In en, this message translates to:
  /// **'The radio couldn\'t start. Try again.'**
  String get radioUnexpected;

  /// Name of the side bar read by screen readers: home, search, library, settings and playlists.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get sideNavigationLabel;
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
