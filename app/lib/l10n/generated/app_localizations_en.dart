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
  String documentTitle(String page, String app) {
    return '$page – $app';
  }

  @override
  String get documentPlayer => 'Player';

  @override
  String get documentAlbum => 'Album';

  @override
  String get documentArtist => 'Artist';

  @override
  String get documentPlaylist => 'Playlist';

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

  @override
  String get legalPrivacyTitle => 'Privacy policy';

  @override
  String get legalNoticeTitle => 'Legal notice';

  @override
  String get legalAccessibilityTitle => 'Accessibility statement';

  @override
  String legalLastUpdated(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Last updated: $dateString';
  }

  @override
  String get legalPrivacySummaryHeading => 'In short';

  @override
  String get legalPrivacySummaryBody =>
      'The app collects nothing for us. Your data stays on your device, except what Google needs so that you can use your YouTube Music account. No ads, no tracking, no audience measurement.';

  @override
  String get legalPrivacyControllerHeading => 'Who is responsible';

  @override
  String get legalPrivacyControllerBody =>
      'Nathan Bertaud, who publishes this app as part of a student project (Master\'s degree).\n\nContact: open an issue at https://github.com/BertaudNathan/YT-MusicCrossPlatformClient/issues. Issues are public: describe your request without any personal data, and we will suggest a private way to continue.';

  @override
  String get legalPrivacyDataHeading => 'What data the app handles';

  @override
  String get legalPrivacyDataBody =>
      '• Your YouTube account: the name and identifier of your channel, to show who is signed in.\n• Your Google sign-in tokens, so that the app can reach your YouTube Music account on your behalf. Your password never goes through the app: you sign in on Google\'s own page.\n\nBoth stay on your device, in the system\'s secure storage (Keychain, Keystore or equivalent). The next section lists what else the app keeps. This policy is updated before the app handles any new data.';

  @override
  String get legalPrivacyDeviceHeading => 'What stays on your device';

  @override
  String get legalPrivacyDeviceBody =>
      'For each account, in a database encrypted with a key of its own:\n• your 10 recent searches (the text only), and their results for 30 minutes, to open them again without a network;\n• the last 10 album and artist pages you opened;\n• the queue and where playback stopped, to resume it after a restart;\n• your library as of its last sync: your playlists (title, number of tracks, visibility), your liked songs, and the description and tracks of the playlists you opened;\n• the images you chose for your playlists;\n• the tracks you downloaded, with the time you asked for them and the time you last played them, used to free up space; their lyrics, unless you choose otherwise; their audio is encrypted next to it;\n• your listening history, if you agreed to it, for your statistics: each track you played, its artists, when and for how long; neither the device nor the place; it is not sent anywhere;\n• the changes that are not sent to your account yet, until they are: songs liked or unliked, playlists created, edited or deleted, tracks added, removed or moved in them.\n\nThis database can\'t be read from another account on the same device. It is kept when you sign out, so you find everything again, and deleted if you tick \"Also delete my data from this device\". On the web, nothing is written: these data are kept in memory until the page is closed.\n\nFor every account on the device: your display settings (language, theme, reduced motion), your audio quality on Wi-Fi and on mobile data, and your download choices (Wi-Fi, quality, lyrics, storage limit), which say nothing about you.';

  @override
  String get legalPrivacyServerHeading => 'The project server';

  @override
  String get legalPrivacyServerBody =>
      'To sign you in with Google, and to reach YouTube, the app goes through a server run by the project. What you search for, the songs you play and your library go through it, but it keeps no account, no token, no search and no library: it only relays each request. To play a song or show its lyrics, it asks YouTube for them without your account, and remembers where to fetch the audio for one hour at most, without knowing who asked. Its technical logs are kept for 30 days at most, with a shortened IP address and without any token, search, song or account identifier. It will be hosted in the European Union.';

  @override
  String get legalPrivacyRecipientsHeading => 'Who receives your data';

  @override
  String get legalPrivacyRecipientsBody =>
      'Google, under its own privacy policy: https://policies.google.com/privacy.\n• With your account: sign-in, your channel and your library, through the YouTube Data API.\n• Without your account: your searches, the album and artist pages, the audio and the lyrics of the songs, asked by the project server; the artwork, downloaded by your device.\n\nLRCLIB (https://lrclib.net), an open lyrics database: when YouTube Music does not have the lyrics you display, or not their timing, the project server asks it for that title and artist, with nothing that identifies you, not even your IP address.\n\nNothing is sold or shared with anyone else.';

  @override
  String get legalPrivacyRetentionHeading => 'Why, and for how long';

  @override
  String get legalPrivacyRetentionBody =>
      'These data are needed to provide the service you ask for: that is their legal basis. Your tokens are kept until you sign out. Your recent searches until you clear them, and their results 30 minutes. Your listening history, for the time you choose in the settings: by default, this year and the year before. The other data of your account stay on the device, replaced as you use the app, until you delete them, or until you have not opened this account for 1, 2 or 5 years, depending on how long you keep your history: everything is then deleted the next time another account opens the app. The server logs, 30 days at most.';

  @override
  String get legalPrivacyRightsHeading => 'Your rights';

  @override
  String get legalPrivacyRightsBody =>
      'You can access, correct, delete or take away your data, and object to their use. In the settings, you can export your listening history and statistics (JSON or CSV), stop the recording and delete what is recorded. To stop everything at once, remove the app\'s access from your Google account: https://myaccount.google.com/permissions. For any other request, contact us as shown above. You can also complain to the CNIL, the French data protection authority: https://www.cnil.fr.';

  @override
  String get legalNoticePublisherHeading => 'Publisher';

  @override
  String get legalNoticePublisherBody =>
      'This app is published by Nathan Bertaud, as an individual, as part of a student project (Master\'s degree). Publication director: Nathan Bertaud.\n\nContact: https://github.com/BertaudNathan/YT-MusicCrossPlatformClient/issues';

  @override
  String get legalNoticeHostingHeading => 'Hosting';

  @override
  String get legalNoticeHostingBody =>
      'The source code and the app downloads are hosted by GitHub, Inc., 88 Colin P. Kelly Jr. Street, San Francisco, CA 94107, United States.\n\nThe project server is not publicly hosted yet: the name, address and phone number of its host will be given here when it is first deployed.';

  @override
  String get legalNoticeTrademarksHeading => 'YouTube and YouTube Music';

  @override
  String get legalNoticeTrademarksBody =>
      'YouTube and YouTube Music are trademarks of Google LLC. This app is not affiliated with, endorsed or sponsored by Google. Music, videos, titles, lyrics and artwork belong to their rights holders.';

  @override
  String get legalNoticeDataHeading => 'Personal data';

  @override
  String get legalNoticeDataBody =>
      'How the app handles your data is explained in the privacy policy, which you can read from the welcome screen without signing in.';

  @override
  String get legalAccessibilityCommitmentHeading => 'Our commitment';

  @override
  String get legalAccessibilityCommitmentBody =>
      'We want everyone to be able to use this app, including with a screen reader, a keyboard, larger text or higher contrast. The target is the French accessibility standard RGAA 4.1, based on WCAG 2.2 level AA.';

  @override
  String get legalAccessibilityStatusHeading => 'Compliance status';

  @override
  String get legalAccessibilityStatusBody =>
      'The app is not compliant with RGAA 4.1. A partial audit of the main journeys, done on 30 December 2026, found ten problems, fixed since. The app still has to be tried with the TalkBack, VoiceOver and NVDA screen readers, and the RGAA criteria assessed one by one, so no compliance rate is given.';

  @override
  String get legalAccessibilityCheckedHeading => 'What is already checked';

  @override
  String get legalAccessibilityCheckedBody =>
      'Automated tests check every screen for:\n• text contrast of at least 4.5:1;\n• touch targets of at least 48 × 48 dp;\n• a name read by screen readers on every control.';

  @override
  String get legalAccessibilityFeedbackHeading => 'Report a problem';

  @override
  String get legalAccessibilityFeedbackBody =>
      'If you cannot use part of the app, tell us at https://github.com/BertaudNathan/YT-MusicCrossPlatformClient/issues: we will help you reach the content another way and fix the problem.';

  @override
  String get legalAccessibilityRemediesHeading => 'Remedies';

  @override
  String get legalAccessibilityRemediesBody =>
      'If you reported a problem and did not get a satisfactory answer, you can contact the Défenseur des droits, the French rights ombudsman: https://www.defenseurdesdroits.fr.';

  @override
  String get signOutButton => 'Sign out';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmMessage =>
      'Your session is removed from this device and the app\'s access to your Google account is revoked. You can sign in again at any time with a code.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get signOutEraseLabel => 'Also delete my data from this device';

  @override
  String signOutEraseDetail(String size) {
    return '$size used. This account\'s history, statistics and downloads on this device will be permanently deleted.';
  }

  @override
  String byteSizeBytes(String size) {
    return '$size B';
  }

  @override
  String byteSizeKilobytes(String size) {
    return '$size kB';
  }

  @override
  String byteSizeMegabytes(String size) {
    return '$size MB';
  }

  @override
  String byteSizeGigabytes(String size) {
    return '$size GB';
  }

  @override
  String homeSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get switchAccountButton => 'Switch account';

  @override
  String get switchAccountConfirmTitle => 'Switch account?';

  @override
  String switchAccountConfirmMessage(String name) {
    return '$name will be signed out; its data stays on this device. A new code appears: on the Google page, pick the account or channel to use.';
  }

  @override
  String get searchTitle => 'Search';

  @override
  String get searchOpenButton => 'Search';

  @override
  String get searchFieldLabel => 'Songs, albums, artists, playlists';

  @override
  String get searchClearFieldButton => 'Clear the text';

  @override
  String get searchFiltersLabel => 'Kind of results';

  @override
  String get searchFilterAll => 'All';

  @override
  String get searchFilterSongs => 'Songs';

  @override
  String get searchFilterVideos => 'Videos';

  @override
  String get searchFilterAlbums => 'Albums';

  @override
  String get searchFilterArtists => 'Artists';

  @override
  String get searchFilterPlaylists => 'Playlists';

  @override
  String get searchLoadingLabel => 'Searching';

  @override
  String get searchNoResultHint =>
      'Check the spelling or try another kind of results.';

  @override
  String get searchKindSong => 'Song';

  @override
  String get searchKindVideo => 'Video';

  @override
  String get searchKindAlbum => 'Album';

  @override
  String get searchKindArtist => 'Artist';

  @override
  String get searchKindPlaylist => 'Playlist';

  @override
  String get searchExplicitLabel => 'Explicit';

  @override
  String get searchRecentTitle => 'Recent searches';

  @override
  String get searchRecentClearButton => 'Clear all';

  @override
  String get searchRecentEmpty =>
      'Search for songs, albums, artists and playlists. Your recent searches stay on this device.';

  @override
  String get searchFailureOffline =>
      'You\'re offline. Searching the catalogue needs a connection.';

  @override
  String get searchFailureUnavailable =>
      'YouTube Music isn\'t responding. Try again in a moment.';

  @override
  String get searchFailureSignedOut =>
      'Your session has ended. Sign in again to search.';

  @override
  String get searchFailureUnexpected => 'The search didn\'t work. Try again.';

  @override
  String get searchRetryButton => 'Try again';

  @override
  String get searchDetailsSeparator => ' · ';

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get searchSuggestionsLabel => 'Suggestions';

  @override
  String searchSuggestionRecent(String query) {
    return '$query, recent search';
  }

  @override
  String searchRecentForgetButton(String query) {
    return 'Remove “$query” from recent searches';
  }

  @override
  String durationMinutesSeconds(String minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String get playerPlayButton => 'Play';

  @override
  String get playerPauseButton => 'Pause';

  @override
  String get playerPreviousButton => 'Previous track';

  @override
  String get playerNextButton => 'Next track';

  @override
  String get playerSeekLabel => 'Position in the track';

  @override
  String get playerLoadingLabel => 'Loading the track';

  @override
  String get playerFailureUnavailable => 'This track can\'t be played.';

  @override
  String get playerFailureOffline =>
      'You\'re offline. This track needs a connection.';

  @override
  String get playerFailureBlocked =>
      'YouTube is limiting requests for now. Try again later.';

  @override
  String get playerFailureUnsupported =>
      'Playback is available in the installed app.';

  @override
  String get playerFailureUnexpected => 'This track couldn\'t be played.';

  @override
  String playerNowPlaying(String title) {
    return 'Now playing $title';
  }

  @override
  String playerPositionValue(String position, String duration) {
    return '$position of $duration';
  }

  @override
  String get playerQueueButtonLabel => 'Queue';

  @override
  String get queueTitle => 'Queue';

  @override
  String get queueNowPlaying => 'Now playing';

  @override
  String get queueUpNext => 'Next up';

  @override
  String get queueNothingNext => 'No track after this one.';

  @override
  String get queueEmpty => 'Nothing is playing';

  @override
  String get queueEmptyHint =>
      'Choose a track in the search to start listening.';

  @override
  String get queueShuffleLabel => 'Shuffle';

  @override
  String get queueRepeatOff => 'Repeat: off';

  @override
  String get queueRepeatAll => 'Repeat: queue';

  @override
  String get queueRepeatOne => 'Repeat: track';

  @override
  String queueTrackActions(String title) {
    return 'More actions for $title';
  }

  @override
  String get queueMoveUp => 'Move up';

  @override
  String get queueMoveDown => 'Move down';

  @override
  String get queueRemove => 'Remove from queue';

  @override
  String get trackPlayNext => 'Play next';

  @override
  String get trackAddToQueue => 'Add to queue';

  @override
  String get trackLike => 'Like';

  @override
  String get trackUnlike => 'Remove from liked tracks';

  @override
  String queueAddedNext(String title) {
    return '$title will play next';
  }

  @override
  String queueAdded(String title) {
    return '$title added to the queue';
  }

  @override
  String queueRemoved(String title) {
    return '$title removed from the queue';
  }

  @override
  String get playerNotificationChannel => 'Playback';

  @override
  String get playerLikeButton => 'Like';

  @override
  String playerOpenFullScreen(String title, String artists) {
    return 'Open the player, $title, $artists';
  }

  @override
  String get playerMinimize => 'Minimize the player';

  @override
  String get languageNativeName => 'English';

  @override
  String get settingsOpenButton => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageSystem => 'System language';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeHighContrast => 'High contrast';

  @override
  String get settingsReduceMotion => 'Reduce animations';

  @override
  String get settingsReduceMotionDetail =>
      'Panels and pages appear without moving, whatever the device setting.';

  @override
  String get settingsContinueWithRadio => 'Keep playing with a radio';

  @override
  String get settingsContinueWithRadioDetail =>
      'When the queue ends, tracks similar to the last one follow. Needs a connection.';

  @override
  String get settingsAudioQualityTitle => 'Audio quality';

  @override
  String get settingsAudioQualityDetail => 'Applies from the next track.';

  @override
  String get settingsAudioQualityUnmetered => 'On Wi-Fi';

  @override
  String get settingsAudioQualityMobile => 'On mobile data';

  @override
  String get settingsAudioQualityLow => 'Low (saves data)';

  @override
  String get settingsAudioQualityNormal => 'Normal';

  @override
  String get settingsAudioQualityHigh => 'High';

  @override
  String get catalogPageLoading => 'Loading';

  @override
  String get catalogPageNotFound =>
      'This page no longer exists on YouTube Music.';

  @override
  String get catalogPageOffline =>
      'You\'re offline. This page needs a connection.';

  @override
  String get catalogPageSignedOut =>
      'Your session has ended. Sign in again to open this page.';

  @override
  String get catalogPageUnexpected =>
      'This page couldn\'t be opened. Try again.';

  @override
  String get albumPlayButton => 'Play';

  @override
  String albumOpenArtist(String name) {
    return 'Open $name\'s page';
  }

  @override
  String get artistTopTracksTitle => 'Top songs';

  @override
  String get artistAlbumsTitle => 'Albums';

  @override
  String get artistSinglesTitle => 'Singles and EPs';

  @override
  String get trackGoToAlbum => 'Go to album';

  @override
  String get trackGoToArtist => 'Go to artist';

  @override
  String get trackGoToArtists => 'Go to artists';

  @override
  String get trackArtistsTitle => 'Artists';

  @override
  String trackGoToArtistNamed(String name) {
    return 'Go to artist $name';
  }

  @override
  String get catalogShowMore => 'Show all';

  @override
  String get catalogShowLess => 'Show less';

  @override
  String get artistAboutTitle => 'About';

  @override
  String get catalogReadMore => 'Read more';

  @override
  String get catalogReadLess => 'Read less';

  @override
  String get libraryOpenButton => 'Library';

  @override
  String get libraryTitle => 'Library';

  @override
  String get librarySyncButton => 'Sync library';

  @override
  String get librarySaveButton => 'Save to library';

  @override
  String get libraryAlbumsTab => 'Albums';

  @override
  String get libraryArtistsTab => 'Artists';

  @override
  String get libraryNoAlbums => 'No saved albums yet. Save one from its page.';

  @override
  String get libraryNoArtists =>
      'No saved artists yet. Save one from their page.';

  @override
  String get libraryRemoveSaved => 'Remove from library';

  @override
  String get libraryFilterLabel => 'Filter the library';

  @override
  String librarySortButton(String order) {
    return 'Sort: $order';
  }

  @override
  String get librarySortRecent => 'Most recent';

  @override
  String get librarySortTitle => 'Title, A to Z';

  @override
  String get librarySortCreator => 'Artist, A to Z';

  @override
  String libraryNoMatch(String query) {
    return 'Nothing matches “$query”.';
  }

  @override
  String get libraryPlaylistsTab => 'Playlists';

  @override
  String get librarySyncing => 'Syncing your library…';

  @override
  String librarySyncedAt(String date) {
    return 'Synced on $date';
  }

  @override
  String libraryOfflineSince(String date) {
    return 'You\'re offline. Library as of $date.';
  }

  @override
  String libraryStaleSince(String date) {
    return 'Couldn\'t sync. Library as of $date.';
  }

  @override
  String get libraryFirstSyncOffline =>
      'You\'re offline. Your library will appear once you\'re back online.';

  @override
  String get libraryFirstSyncFailed =>
      'Your library couldn\'t be loaded. Try again.';

  @override
  String get libraryNoPlaylists => 'No playlists yet.';

  @override
  String get libraryNoLikedTracks => 'No liked songs yet.';

  @override
  String libraryTrackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
      zero: 'No tracks',
    );
    return '$_temp0';
  }

  @override
  String get libraryVisibilityPublic => 'Public';

  @override
  String get libraryVisibilityUnlisted => 'Unlisted';

  @override
  String get libraryVisibilityPrivate => 'Private';

  @override
  String get playlistSyncButton => 'Sync playlist';

  @override
  String get playlistSyncing => 'Syncing the playlist…';

  @override
  String playlistOfflineSince(String date) {
    return 'You\'re offline. Playlist as of $date.';
  }

  @override
  String playlistStaleSince(String date) {
    return 'Couldn\'t sync. Playlist as of $date.';
  }

  @override
  String get playlistFirstSyncOffline =>
      'You\'re offline. This playlist will appear once you\'re back online.';

  @override
  String get playlistFirstSyncFailed =>
      'This playlist couldn\'t be loaded. Try again.';

  @override
  String get playlistNotFound => 'This playlist no longer exists.';

  @override
  String get playlistNoTracks => 'This playlist has no tracks.';

  @override
  String get playlistPlayButton => 'Play';

  @override
  String get playlistShuffleButton => 'Shuffle';

  @override
  String get offlineBanner =>
      'You\'re offline. Only what\'s kept on this device is available.';

  @override
  String get offlineBackOnline => 'Back online';

  @override
  String get pendingChangesTitle => 'Changes to sync';

  @override
  String pendingChangesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to sync',
      one: '1 change waiting to sync',
    );
    return '$_temp0';
  }

  @override
  String pendingChangesFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes could not be synced',
      one: '1 change could not be synced',
    );
    return '$_temp0';
  }

  @override
  String get pendingChangesEmpty => 'Everything is synced.';

  @override
  String get pendingChangesOfflineHint =>
      'You\'re offline. They will be sent once you\'re back online.';

  @override
  String pendingChangeLike(String title) {
    return 'Like “$title”';
  }

  @override
  String pendingChangeUnlike(String title) {
    return 'Remove “$title” from liked songs';
  }

  @override
  String get pendingChangeUnknown => 'Change that can\'t be read';

  @override
  String get pendingChangeWaitingStatus => 'Waiting to be sent';

  @override
  String pendingChangeRetryAt(String time) {
    return 'Next try at $time';
  }

  @override
  String get pendingChangeFailedStatus => 'Refused by your account: not synced';

  @override
  String get pendingChangeRetry => 'Try again';

  @override
  String get pendingChangeForget => 'Forget';

  @override
  String get pendingChangeForgotten =>
      'Change forgotten. Your account keeps its version.';

  @override
  String get playlistFormName => 'Name';

  @override
  String get playlistFormDescription => 'Description';

  @override
  String get playlistFormVisibility => 'Visibility';

  @override
  String get playlistFormPublicDetail => 'Anyone can find and play it';

  @override
  String get playlistFormUnlistedDetail =>
      'Only people with its link can see it';

  @override
  String get playlistFormPrivateDetail => 'Only you can see it';

  @override
  String get playlistFormImage => 'Image';

  @override
  String get playlistFormImagePreview => 'Chosen image of the playlist';

  @override
  String get playlistFormChooseImage => 'Choose an image';

  @override
  String get playlistFormRemoveImage => 'Remove the chosen image';

  @override
  String get playlistFormCreate => 'Create the playlist';

  @override
  String get playlistFormSave => 'Save';

  @override
  String get playlistTitleEmpty => 'Give the playlist a name.';

  @override
  String get playlistTitleTooLong => '150 characters at most.';

  @override
  String get playlistDescriptionTooLong => '5,000 characters at most.';

  @override
  String get playlistHtmlTag => 'HTML tags are not allowed.';

  @override
  String get playlistImageFormat => 'Choose a PNG or JPEG image.';

  @override
  String get playlistImageTooLarge => 'Choose an image of 2 MB at most.';

  @override
  String get playlistImageNotSquare => 'Choose a square image.';

  @override
  String get dialogClose => 'Close';

  @override
  String get libraryCreatePlaylist => 'Create a playlist';

  @override
  String get playlistCreateTitle => 'New playlist';

  @override
  String get libraryPlaylistNotSynced => 'Not synced yet';

  @override
  String pendingChangeCreatePlaylist(String title) {
    return 'Create the playlist “$title”';
  }

  @override
  String playlistCreatedAnnouncement(String title) {
    return 'Playlist “$title” created. It will be synced as soon as possible.';
  }

  @override
  String get playlistCropTitle => 'Crop the image';

  @override
  String get playlistCropArea =>
      'Image to crop. Drag it to move it; pinch or scroll to zoom.';

  @override
  String get playlistCropMoveLeft => 'Move the image left';

  @override
  String get playlistCropMoveRight => 'Move the image right';

  @override
  String get playlistCropMoveUp => 'Move the image up';

  @override
  String get playlistCropMoveDown => 'Move the image down';

  @override
  String get playlistCropZoomIn => 'Zoom in';

  @override
  String get playlistCropZoomOut => 'Zoom out';

  @override
  String get playlistCropConfirm => 'Use this image';

  @override
  String get playlistEditAction => 'Edit';

  @override
  String get playlistEditTitle => 'Edit the playlist';

  @override
  String playlistEditedMessage(String title) {
    return 'Playlist “$title” saved.';
  }

  @override
  String get playlistDeleteAction => 'Delete';

  @override
  String get playlistDeleteTitle => 'Delete this playlist?';

  @override
  String playlistDeleteMessage(String title) {
    return '“$title” will be deleted from your YouTube account, on all your devices. This can\'t be undone.';
  }

  @override
  String playlistDeletedMessage(String title) {
    return 'Playlist “$title” deleted.';
  }

  @override
  String pendingChangeUpdatePlaylist(String title) {
    return 'Edit the playlist “$title”';
  }

  @override
  String pendingChangeDeletePlaylist(String title) {
    return 'Delete the playlist “$title”';
  }

  @override
  String get trackAddToPlaylist => 'Add to a playlist';

  @override
  String get playlistChoiceNone => 'Create one from your library.';

  @override
  String playlistTrackAdded(String track, String playlist) {
    return '“$track” added to “$playlist”.';
  }

  @override
  String playlistTrackAlreadyThere(String track, String playlist) {
    return '“$track” is already in “$playlist”.';
  }

  @override
  String pendingChangeAddToPlaylist(String track, String playlist) {
    return 'Add “$track” to “$playlist”';
  }

  @override
  String get playlistRemoveTrack => 'Remove from the playlist';

  @override
  String playlistTrackRemoved(String track, String playlist) {
    return '“$track” removed from “$playlist”.';
  }

  @override
  String playlistTrackMoved(String track, int position, int total) {
    return '“$track” is now number $position of $total.';
  }

  @override
  String pendingChangeRemoveFromPlaylist(String track, String playlist) {
    return 'Remove “$track” from “$playlist”';
  }

  @override
  String pendingChangeMoveInPlaylist(String track, String playlist) {
    return 'Move “$track” in “$playlist”';
  }

  @override
  String get playlistArrangeAction => 'Edit tracks';

  @override
  String playlistSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks selected',
      one: '1 track selected',
      zero: 'No track selected',
    );
    return '$_temp0';
  }

  @override
  String get playlistArrangeSave => 'Save';

  @override
  String get playlistRemoveSelection => 'Remove selection';

  @override
  String playlistRemoveOne(String track) {
    return 'Remove “$track”';
  }

  @override
  String playlistRemoveTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remove $count tracks?',
      one: 'Remove this track?',
    );
    return '$_temp0';
  }

  @override
  String playlistRemoveMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'They will leave the playlist once you save.',
      one: 'It will leave the playlist once you save.',
    );
    return '$_temp0';
  }

  @override
  String get playlistRemoveConfirm => 'Remove';

  @override
  String get playlistSelectionActions => 'More actions for the selection';

  @override
  String get playlistSelectAll => 'Select all';

  @override
  String get playlistLikeSelection => 'Like all';

  @override
  String get playlistUnlikeSelection => 'Unlike all';

  @override
  String get playlistSelectionLiked => 'Tracks liked.';

  @override
  String get playlistSelectionUnliked => 'Tracks no longer liked.';

  @override
  String get playlistAddSelection => 'Add to playlists';

  @override
  String get playlistAddConfirm => 'Add';

  @override
  String playlistSelectionAdded(String playlists) {
    return 'Added to $playlists.';
  }

  @override
  String playlistSelectionAlreadyThere(String playlists) {
    return 'Already in $playlists.';
  }

  @override
  String get playlistDiscardTitle => 'Discard your changes?';

  @override
  String get playlistDiscardMessage =>
      'The tracks you moved or removed will go back to their place.';

  @override
  String get playlistDiscardConfirm => 'Discard';

  @override
  String get trackDownload => 'Download';

  @override
  String get trackDownloadCancel => 'Cancel download';

  @override
  String get trackDownloadRemove => 'Remove download';

  @override
  String downloadsStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks to download',
      one: '1 track to download',
    );
    return '$_temp0';
  }

  @override
  String downloadsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads removed',
      one: '1 download removed',
    );
    return '$_temp0';
  }

  @override
  String get downloadOffline =>
      'You are offline: downloading needs a connection.';

  @override
  String get downloadUnsupported =>
      'Downloads are not available in the browser. Use the app on a phone or computer to listen offline.';

  @override
  String get downloadUnavailable =>
      'Your account’s space on this device is not open. Try again in a moment.';

  @override
  String get downloadStatusDone => 'Downloaded';

  @override
  String get downloadStatusWaiting => 'Waiting to download';

  @override
  String downloadStatusProgress(int percent) {
    return 'Downloading, $percent%';
  }

  @override
  String get downloadStatusFailed => 'Download failed';

  @override
  String get downloadAllButton => 'Download';

  @override
  String downloadAllCancel(int done, int total) {
    return 'Cancel download ($done/$total)';
  }

  @override
  String get downloadAllRemove => 'Remove downloads';

  @override
  String downloadAllRemoveMessage(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0 of “$title” will no longer play offline.';
  }

  @override
  String get libraryDownloadsTab => 'Downloads';

  @override
  String get libraryNoDownloads =>
      'No downloads yet. Choose “Download” in the menu of a track, or on an album or playlist page.';

  @override
  String get settingsDownloadsTitle => 'Downloads';

  @override
  String get settingsDownloadWifiOnly => 'Download on Wi-Fi only';

  @override
  String get settingsDownloadWifiOnlyDetail =>
      'Downloads wait for Wi-Fi or Ethernet, to spare your mobile data.';

  @override
  String get settingsDownloadQuality => 'Download quality';

  @override
  String get settingsDownloadLyrics => 'Download lyrics with songs';

  @override
  String get settingsDownloadLyricsDetail =>
      'To read them without a network. Lyrics already downloaded stay with their songs.';

  @override
  String get settingsDownloadQualityDetail =>
      'Applies to the next downloads, on any network.';

  @override
  String get downloadStatusNoRoom => 'Not downloaded: storage limit reached';

  @override
  String downloadStorageUsed(String size) {
    return '$size used';
  }

  @override
  String downloadStorageUsedOf(String size, String limit) {
    return '$size used of $limit';
  }

  @override
  String downloadsNoRoom(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks do',
      one: '1 track does',
    );
    return '$_temp0 not fit under the storage limit. Raise it in the settings or remove downloads, then download again.';
  }

  @override
  String get downloadsRemoveAll => 'Remove all downloads';

  @override
  String downloadsRemoveAllMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0 will be removed from this device, downloads in progress included. Your library does not change.';
  }

  @override
  String get settingsDownloadStorage => 'Storage used by downloads';

  @override
  String get settingsDownloadQuota => 'Storage limit';

  @override
  String get settingsDownloadQuotaDetail =>
      'Once the limit is reached, a new download replaces the ones you played least recently.';

  @override
  String get settingsDownloadQuotaNone => 'No limit';

  @override
  String get settingsDownloadQuotaLower => 'Lower the storage limit?';

  @override
  String settingsDownloadQuotaLowerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count downloads',
      one: '1 download',
    );
    return '$_temp0 will be removed from this device, starting with the least recently played.';
  }

  @override
  String get settingsDownloadQuotaLowerConfirm => 'Lower and remove';

  @override
  String downloadsSectionActive(int count) {
    return 'In progress ($count)';
  }

  @override
  String downloadsSectionFailed(int count) {
    return 'Failed ($count)';
  }

  @override
  String downloadsSectionDone(int count) {
    return 'Downloaded ($count)';
  }

  @override
  String get downloadNoticeChannel => 'Downloads';

  @override
  String downloadNoticeRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Downloading $count tracks',
      one: 'Downloading 1 track',
    );
    return '$_temp0';
  }

  @override
  String downloadNoticeProgress(int done, int total, int percent) {
    return '$done of $total · $percent%';
  }

  @override
  String downloadNoticeDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks downloaded',
      one: '1 track downloaded',
      zero: 'No track downloaded',
    );
    return '$_temp0';
  }

  @override
  String get downloadNoticeReady => 'Ready to play offline.';

  @override
  String downloadNoticeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failed: touch to see them.',
      one: '1 failed: touch to see it.',
    );
    return '$_temp0';
  }

  @override
  String searchLocalResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results on this device',
      one: '1 result on this device',
      zero: 'No results on this device',
    );
    return '$_temp0';
  }

  @override
  String get searchLocalNotice =>
      'You\'re offline: only your library and downloads are searched.';

  @override
  String get searchLocalNoResultHint =>
      'The whole catalogue will be searched once you are back online.';

  @override
  String get likedPlaylistTitle => 'Liked songs';

  @override
  String get likedPlaylistKind => 'Automatic playlist';

  @override
  String get listeningNoticeTitle => 'Your data stay on this device';

  @override
  String get listeningNoticeDevice =>
      'Your library, your recent searches and your downloads are kept here, encrypted, in a space of your account only. The project\'s server keeps none of it. Google only receives what it takes to use your account and play the music.';

  @override
  String get listeningNoticeHistoryTitle =>
      'Would you like a listening history?';

  @override
  String get listeningNoticeHistory =>
      'To work out your statistics, the app can note each track you play, its artists, when and for how long. This history stays on this device, by default for this year and the year before: it is sent neither to the project\'s server nor to YouTube. You can change your mind in the settings.';

  @override
  String get listeningNoticeAllow => 'Record my history';

  @override
  String get listeningNoticeRefuse => 'Don\'t record';

  @override
  String get settingsListeningTitle => 'Listening history';

  @override
  String get settingsListeningRecord =>
      'Record my listening history in the app';

  @override
  String get settingsListeningRecordDetail =>
      'For your statistics. It stays on this device, for this account.';

  @override
  String get listeningStopTitle => 'Stop recording?';

  @override
  String get listeningStopMessage =>
      'What you play from now on won\'t count in your statistics.';

  @override
  String get listeningStopConfirm => 'Stop';

  @override
  String get listeningStopErase => 'Also delete the history already recorded';

  @override
  String get listeningStopEraseDetail => 'This can\'t be undone.';

  @override
  String get listeningErased => 'Listening history deleted';

  @override
  String get listeningEraseFailed =>
      'Recording is off, but part of your request failed. Try again in the settings.';

  @override
  String get listeningChoiceNotSaved =>
      'Your choice couldn\'t be saved: it applies until the app is closed or you sign out.';

  @override
  String get listeningExportTitle => 'Export my listening data';

  @override
  String get listeningExportDetail =>
      'Your history and statistics, in a file you keep';

  @override
  String get listeningExportWarning =>
      'You choose where to save the file. It isn\'t encrypted: anyone who can open it can read what you played.';

  @override
  String get listeningExportJson => 'Everything (JSON)';

  @override
  String get listeningExportJsonDetail =>
      'Complete, to keep or use in another app';

  @override
  String get listeningExportListens => 'History (CSV)';

  @override
  String get listeningExportListensDetail =>
      'One line per listen, for a spreadsheet';

  @override
  String get listeningExportStats => 'Statistics (CSV)';

  @override
  String get listeningExportStatsDetail =>
      'Minutes and rankings of each year, for a spreadsheet';

  @override
  String get listeningExportSaved => 'File saved';

  @override
  String get listeningExportEmpty => 'There is nothing to export yet';

  @override
  String get listeningExportFailed =>
      'The file couldn\'t be saved. Try again, or choose another place.';

  @override
  String get listeningHistoryTitle => 'My listens';

  @override
  String get listeningHistoryDetail =>
      'See what is recorded, delete a listen or a year';

  @override
  String get listeningHistoryEmpty => 'No listens recorded';

  @override
  String get listeningHistoryFailed => 'Your listens couldn\'t be read.';

  @override
  String get listeningHistoryLoading => 'Loading your listens';

  @override
  String get listeningDeleteOne => 'Delete this listen';

  @override
  String get listeningDeleteOneTitle => 'Delete this listen?';

  @override
  String listeningDeleteOneMessage(String title, String moment) {
    return '“$title”, $moment. It will no longer count in your statistics. This can\'t be undone.';
  }

  @override
  String get listeningOneDeleted => 'Listen deleted';

  @override
  String listeningDeleteYear(String year) {
    return 'Delete the listens of $year';
  }

  @override
  String listeningDeleteYearMessage(String year) {
    return 'Everything you played in $year will leave your history and your statistics. This can\'t be undone.';
  }

  @override
  String listeningYearDeleted(String year) {
    return 'Listens of $year deleted';
  }

  @override
  String get listeningDeleteFailed => 'The deletion failed. Try again.';

  @override
  String get listeningRetentionTitle => 'How long to keep the history';

  @override
  String get listeningRetentionDetail =>
      'Older listens are deleted from this device, with their statistics and retrospective. If you don\'t come back to this account, all its data on this device, downloads included, is deleted after 1, 2 or 5 years, depending on your choice.';

  @override
  String get listeningRetentionOne => 'This year only';

  @override
  String get listeningRetentionTwo => 'This year and the year before';

  @override
  String get listeningRetentionFive => 'This year and the four before';

  @override
  String get listeningRetentionShorter => 'Keep less history?';

  @override
  String listeningRetentionShorterMessage(String year) {
    return 'Any listens from before $year will be deleted from this device, with their statistics and retrospective. This can\'t be undone.';
  }

  @override
  String get listeningRetentionNotSaved =>
      'Your choice couldn\'t be saved. Try again.';

  @override
  String get listeningRetentionNotErased =>
      'Your choice is saved, but the older listens couldn\'t be deleted yet: they will be the next time the app opens.';

  @override
  String get otherSessionsTitle => 'Other sessions on this device';

  @override
  String get otherSession => 'Other session';

  @override
  String otherSessionDetail(String date, String size) {
    return 'Last used on $date · $size';
  }

  @override
  String otherSessionDelete(String date) {
    return 'Delete the data of the session last used on $date';
  }

  @override
  String get otherSessionDeleteTitle => 'Delete this session\'s data?';

  @override
  String get otherSessionDeleteMessage =>
      'Its history, statistics, downloads and any changes not sent yet will be deleted from this device, whoever they belong to. The YouTube account itself is not touched. This can\'t be undone.';

  @override
  String get otherSessionDeleted => 'Session data deleted';

  @override
  String get listeningEraseTitle => 'Delete the recorded history';

  @override
  String get listeningEraseMessage =>
      'Everything kept on this device about what this account played will be deleted. This can\'t be undone.';

  @override
  String get listeningEraseConfirm => 'Delete';

  @override
  String get statsTitle => 'My statistics';

  @override
  String statsYearTitle(String year) {
    return 'My statistics of $year';
  }

  @override
  String statsMinutes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString minutes listened',
      one: '1 minute listened',
    );
    return '$_temp0';
  }

  @override
  String statsSince(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Recorded since $dateString';
  }

  @override
  String get statsRecordingOff =>
      'Recording is off: what you play now doesn\'t count.';

  @override
  String get statsTopArtists => 'Top artists';

  @override
  String get statsTopTracks => 'Top tracks';

  @override
  String statsArtistMinutes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString min',
      zero: 'Less than a minute',
    );
    return '$_temp0';
  }

  @override
  String statsTrackPlays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString plays',
      one: '1 play',
    );
    return '$_temp0';
  }

  @override
  String get statsNoTopTracks =>
      'A track is ranked after 30 seconds of listening.';

  @override
  String get statsEmptyTitle => 'Nothing listened to this year yet';

  @override
  String get statsEmptyDetail =>
      'Play a track: your statistics will show up here.';

  @override
  String get statsOffTitle => 'The listening history is off';

  @override
  String get statsOffDetail =>
      'Turn it on in the settings to get statistics. It stays on this device.';

  @override
  String get statsOpenSettings => 'Open the settings';

  @override
  String get statsUnavailable =>
      'Statistics are not available here: nothing is kept on this device.';

  @override
  String get statsFailed => 'Your statistics couldn\'t be read.';

  @override
  String get statsLoading => 'Working out your statistics';

  @override
  String get settingsOpenStats => 'See the statistics';

  @override
  String get statsYearChoice => 'Year';

  @override
  String get retrospectiveTitle => 'My year in music';

  @override
  String retrospectiveYearTitle(String year) {
    return 'My $year in music';
  }

  @override
  String retrospectiveTooSoon(String year) {
    return 'The $year retrospective will be available from December 1, $year.';
  }

  @override
  String retrospectiveEmpty(String year) {
    return 'No listening kept for $year';
  }

  @override
  String get retrospectiveNoArtists =>
      'The artists of your tracks are not known.';

  @override
  String retrospectiveRank(int rank, String name) {
    return '$rank. $name';
  }

  @override
  String get retrospectivePrevious => 'Previous card';

  @override
  String get retrospectiveNext => 'Next card';

  @override
  String retrospectivePosition(int card, int total) {
    return '$card of $total';
  }

  @override
  String retrospectivePositionLabel(int card, int total, String title) {
    return 'Card $card of $total: $title';
  }

  @override
  String get lyricsTitle => 'Lyrics';

  @override
  String get lyricsLoading => 'Loading the lyrics';

  @override
  String get lyricsNone => 'No lyrics for this track.';

  @override
  String get lyricsOffline => 'You are offline. Lyrics need a connection.';

  @override
  String get lyricsSignedOut =>
      'Your session has ended. Sign in again to read the lyrics.';

  @override
  String get lyricsUnexpected => 'The lyrics could not be loaded. Try again.';

  @override
  String get lyricsFollow => 'Follow the music';

  @override
  String get lyricsPlayFromHere => 'play from here';

  @override
  String get radioStart => 'Start radio';

  @override
  String radioStarting(String name) {
    return 'Starting a radio from $name…';
  }

  @override
  String get radioOffline =>
      'You\'re offline. Starting a radio needs a connection.';

  @override
  String radioNone(String name) {
    return 'There is no radio for $name.';
  }

  @override
  String get radioSignedOut =>
      'Your session has ended. Sign in again to start a radio.';

  @override
  String get radioUnexpected => 'The radio couldn\'t start. Try again.';

  @override
  String get sideNavigationLabel => 'Navigation';
}
