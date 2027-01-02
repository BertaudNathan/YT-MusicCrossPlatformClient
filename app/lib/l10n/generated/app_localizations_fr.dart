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
  String documentTitle(String page, String app) {
    return '$page – $app';
  }

  @override
  String get documentPlayer => 'Lecteur';

  @override
  String get documentAlbum => 'Album';

  @override
  String get documentArtist => 'Artiste';

  @override
  String get documentPlaylist => 'Playlist';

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

  @override
  String get legalPrivacyTitle => 'Politique de confidentialité';

  @override
  String get legalNoticeTitle => 'Mentions légales';

  @override
  String get legalAccessibilityTitle => 'Déclaration d\'accessibilité';

  @override
  String legalLastUpdated(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Dernière mise à jour : $dateString';
  }

  @override
  String get legalPrivacySummaryHeading => 'En bref';

  @override
  String get legalPrivacySummaryBody =>
      'L\'app ne collecte rien pour nous. Vos données restent sur votre appareil, sauf ce dont Google a besoin pour que vous utilisiez votre compte YouTube Music. Ni publicité, ni pistage, ni mesure d\'audience.';

  @override
  String get legalPrivacyControllerHeading => 'Qui est responsable';

  @override
  String get legalPrivacyControllerBody =>
      'Nathan Bertaud, qui publie cette app dans le cadre d\'un projet étudiant (Master 2).\n\nContact : ouvrez une issue sur https://github.com/BertaudNathan/YT-MusicCrossPlatformClient/issues. Les issues sont publiques : décrivez votre demande sans donnée personnelle, nous vous proposerons un moyen d\'échange privé.';

  @override
  String get legalPrivacyDataHeading => 'Quelles données l\'app traite';

  @override
  String get legalPrivacyDataBody =>
      '• Votre compte YouTube : le nom et l\'identifiant de votre chaîne, pour afficher qui est connecté.\n• Vos jetons de connexion Google, pour que l\'app accède à votre compte YouTube Music à votre place. Votre mot de passe ne passe jamais par l\'app : vous vous connectez sur la page de Google.\n\nLes deux restent sur votre appareil, dans le stockage sécurisé du système (Trousseau, Keystore ou équivalent). La section suivante liste ce que l\'app garde d\'autre. Cette politique est mise à jour avant que l\'app traite toute nouvelle donnée.';

  @override
  String get legalPrivacyDeviceHeading => 'Ce qui est gardé sur votre appareil';

  @override
  String get legalPrivacyDeviceBody =>
      'Pour chaque compte, dans une base chiffrée avec une clé qui lui est propre :\n• vos 10 recherches récentes (le texte seul), et leurs résultats pendant 30 minutes, pour les rouvrir sans réseau ;\n• les 10 dernières pages d\'album et d\'artiste ouvertes ;\n• la file d\'écoute et l\'endroit où la lecture s\'est arrêtée, pour la reprendre après un redémarrage ;\n• votre bibliothèque telle qu\'à sa dernière synchronisation : vos playlists (titre, nombre de titres, visibilité), vos titres aimés, la description et les titres des playlists ouvertes ;\n• les images choisies pour vos playlists ;\n• les titres téléchargés, avec l\'heure de leur demande et celle de leur dernière lecture, qui sert à libérer de la place ; leurs paroles, sauf choix contraire ; leur audio est chiffré à côté ;\n• votre historique d\'écoute, si vous l\'avez accepté, pour vos statistiques : chaque titre écouté, ses artistes, quand et combien de temps ; ni l\'appareil, ni le lieu ; il n\'est envoyé nulle part ;\n• les modifications pas encore envoyées à votre compte, jusqu\'à leur envoi : titres aimés ou retirés des titres aimés, playlists créées, modifiées ou supprimées, titres ajoutés, retirés ou déplacés.\n\nCette base est illisible depuis un autre compte du même appareil. Elle est gardée à la déconnexion, pour que vous retrouviez tout, et supprimée si vous cochez « Supprimer aussi mes données de cet appareil ». Sur le web, rien n\'est écrit : ces données restent en mémoire jusqu\'à la fermeture de la page.\n\nPour tous les comptes de l\'appareil : vos réglages d\'affichage (langue, thème, animations réduites), la qualité audio en Wi-Fi et en données mobiles, et vos choix de téléchargement (Wi-Fi, qualité, paroles, limite de stockage), qui ne disent rien de vous.';

  @override
  String get legalPrivacyServerHeading => 'Le serveur du projet';

  @override
  String get legalPrivacyServerBody =>
      'Pour vous connecter avec Google et accéder à YouTube, l\'app passe par un serveur du projet. Ce que vous cherchez, les titres que vous écoutez et votre bibliothèque y transitent, mais il ne garde ni compte, ni jeton, ni recherche, ni bibliothèque : il relaie seulement chaque requête. Pour lire un titre ou afficher ses paroles, il les demande à YouTube sans votre compte, et retient où chercher l\'audio pendant une heure au plus, sans savoir qui l\'a demandé. Ses journaux techniques sont conservés 30 jours au plus, avec une adresse IP raccourcie et sans jeton, recherche, titre ni identifiant de compte. Il sera hébergé dans l\'Union européenne.';

  @override
  String get legalPrivacyRecipientsHeading => 'Qui reçoit vos données';

  @override
  String get legalPrivacyRecipientsBody =>
      'Google, selon ses propres règles : https://policies.google.com/privacy.\n• Avec votre compte : la connexion, votre chaîne et votre bibliothèque, par l\'API YouTube Data.\n• Sans votre compte : vos recherches, les pages d\'album et d\'artiste, l\'audio et les paroles des titres, demandés par le serveur du projet ; les pochettes, téléchargées par votre appareil.\n\nLRCLIB (https://lrclib.net), une base de paroles ouverte : quand YouTube Music n\'a pas les paroles que vous affichez, ou pas leur minutage, le serveur du projet lui demande ce titre et son artiste, sans rien qui vous désigne, ni votre adresse IP.\n\nRien n\'est vendu ni transmis à qui que ce soit d\'autre.';

  @override
  String get legalPrivacyRetentionHeading => 'Pourquoi, et combien de temps';

  @override
  String get legalPrivacyRetentionBody =>
      'Ces données sont nécessaires au service que vous demandez : c\'est leur base légale. Vos jetons sont conservés jusqu\'à votre déconnexion. Vos recherches récentes jusqu\'à ce que vous les effaciez, et leurs résultats 30 minutes. Votre historique d\'écoute, le temps que vous choisissez dans les paramètres : par défaut, l\'année en cours et la précédente. Les autres données de votre compte restent sur l\'appareil, remplacées au fil de l\'usage, jusqu\'à ce que vous les supprimiez, ou que vous n\'ayez pas ouvert ce compte pendant 1, 2 ou 5 ans, selon la durée choisie pour l\'historique : tout est alors supprimé à la prochaine ouverture de l\'app par un autre compte. Les journaux du serveur, 30 jours au plus.';

  @override
  String get legalPrivacyRightsHeading => 'Vos droits';

  @override
  String get legalPrivacyRightsBody =>
      'Vous pouvez accéder à vos données, les corriger, les effacer, les récupérer et vous opposer à leur utilisation. Dans les paramètres, vous pouvez exporter votre historique d\'écoute et vos statistiques (JSON ou CSV), arrêter l\'enregistrement et supprimer ce qui est enregistré. Pour tout arrêter d\'un coup, retirez l\'accès de l\'app depuis votre compte Google : https://myaccount.google.com/permissions. Pour toute autre demande, contactez-nous comme indiqué plus haut. Vous pouvez aussi adresser une réclamation à la CNIL : https://www.cnil.fr.';

  @override
  String get legalNoticePublisherHeading => 'Éditeur';

  @override
  String get legalNoticePublisherBody =>
      'Cette app est éditée par Nathan Bertaud, à titre personnel, dans le cadre d\'un projet étudiant (Master 2). Directeur de la publication : Nathan Bertaud.\n\nContact : https://github.com/BertaudNathan/YT-MusicCrossPlatformClient/issues';

  @override
  String get legalNoticeHostingHeading => 'Hébergement';

  @override
  String get legalNoticeHostingBody =>
      'Le code source et les téléchargements de l\'app sont hébergés par GitHub, Inc., 88 Colin P. Kelly Jr. Street, San Francisco, CA 94107, États-Unis.\n\nLe serveur du projet n\'est pas encore hébergé publiquement : le nom, l\'adresse et le téléphone de son hébergeur seront indiqués ici lors de son premier déploiement.';

  @override
  String get legalNoticeTrademarksHeading => 'YouTube et YouTube Music';

  @override
  String get legalNoticeTrademarksBody =>
      'YouTube et YouTube Music sont des marques de Google LLC. Cette app n\'est ni affiliée à Google, ni approuvée ou soutenue par Google. Musiques, vidéos, titres, paroles et pochettes appartiennent à leurs ayants droit.';

  @override
  String get legalNoticeDataHeading => 'Données personnelles';

  @override
  String get legalNoticeDataBody =>
      'La façon dont l\'app traite vos données est expliquée dans la politique de confidentialité, consultable depuis l\'écran d\'accueil sans être connecté.';

  @override
  String get legalAccessibilityCommitmentHeading => 'Notre engagement';

  @override
  String get legalAccessibilityCommitmentBody =>
      'Nous voulons que chacun puisse utiliser cette app, y compris avec un lecteur d\'écran, au clavier, avec un texte agrandi ou un contraste renforcé. L\'objectif est le référentiel RGAA 4.1, fondé sur les WCAG 2.2 niveau AA.';

  @override
  String get legalAccessibilityStatusHeading => 'État de conformité';

  @override
  String get legalAccessibilityStatusBody =>
      'L\'app est non conforme au RGAA 4.1. Un audit partiel des parcours principaux, fait le 30 décembre 2026, a trouvé dix défauts, corrigés depuis. Il reste à essayer l\'app avec les lecteurs d\'écran TalkBack, VoiceOver et NVDA, et à évaluer les critères du RGAA un par un : aucun taux de conformité n\'est donc donné.';

  @override
  String get legalAccessibilityCheckedHeading => 'Ce qui est déjà vérifié';

  @override
  String get legalAccessibilityCheckedBody =>
      'Des tests automatiques vérifient sur chaque écran :\n• un contraste du texte d\'au moins 4,5:1 ;\n• des zones tactiles d\'au moins 48 × 48 dp ;\n• un nom lu par les lecteurs d\'écran sur chaque commande.';

  @override
  String get legalAccessibilityFeedbackHeading => 'Signaler un problème';

  @override
  String get legalAccessibilityFeedbackBody =>
      'Si vous ne pouvez pas utiliser une partie de l\'app, signalez-le sur https://github.com/BertaudNathan/YT-MusicCrossPlatformClient/issues : nous vous aiderons à accéder au contenu autrement et corrigerons le problème.';

  @override
  String get legalAccessibilityRemediesHeading => 'Voies de recours';

  @override
  String get legalAccessibilityRemediesBody =>
      'Si vous avez signalé un problème sans obtenir de réponse satisfaisante, vous pouvez saisir le Défenseur des droits : https://www.defenseurdesdroits.fr.';

  @override
  String get signOutButton => 'Se déconnecter';

  @override
  String get signOutConfirmTitle => 'Se déconnecter ?';

  @override
  String get signOutConfirmMessage =>
      'Votre session est effacée de cet appareil et l\'accès de l\'app à votre compte Google est révoqué. Vous pourrez vous reconnecter à tout moment avec un code.';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get signOutEraseLabel => 'Supprimer aussi mes données de cet appareil';

  @override
  String signOutEraseDetail(String size) {
    return '$size occupés. L\'historique, les statistiques et les téléchargements de ce compte sur cet appareil seront définitivement supprimés.';
  }

  @override
  String byteSizeBytes(String size) {
    return '$size o';
  }

  @override
  String byteSizeKilobytes(String size) {
    return '$size ko';
  }

  @override
  String byteSizeMegabytes(String size) {
    return '$size Mo';
  }

  @override
  String byteSizeGigabytes(String size) {
    return '$size Go';
  }

  @override
  String homeSignedInAs(String name) {
    return 'Connecté en tant que $name';
  }

  @override
  String get switchAccountButton => 'Changer de compte';

  @override
  String get switchAccountConfirmTitle => 'Changer de compte ?';

  @override
  String switchAccountConfirmMessage(String name) {
    return '$name sera déconnecté ; ses données restent sur cet appareil. Un nouveau code s\'affiche : sur la page Google, choisissez le compte ou la chaîne à utiliser.';
  }

  @override
  String get searchTitle => 'Rechercher';

  @override
  String get searchOpenButton => 'Rechercher';

  @override
  String get searchFieldLabel => 'Titres, albums, artistes, playlists';

  @override
  String get searchClearFieldButton => 'Effacer le texte';

  @override
  String get searchFiltersLabel => 'Genre de résultats';

  @override
  String get searchFilterAll => 'Tout';

  @override
  String get searchFilterSongs => 'Titres';

  @override
  String get searchFilterVideos => 'Clips';

  @override
  String get searchFilterAlbums => 'Albums';

  @override
  String get searchFilterArtists => 'Artistes';

  @override
  String get searchFilterPlaylists => 'Playlists';

  @override
  String get searchLoadingLabel => 'Recherche en cours';

  @override
  String get searchNoResultHint =>
      'Vérifiez l\'orthographe ou essayez un autre genre de résultats.';

  @override
  String get searchKindSong => 'Titre';

  @override
  String get searchKindVideo => 'Clip';

  @override
  String get searchKindAlbum => 'Album';

  @override
  String get searchKindArtist => 'Artiste';

  @override
  String get searchKindPlaylist => 'Playlist';

  @override
  String get searchExplicitLabel => 'Explicite';

  @override
  String get searchRecentTitle => 'Recherches récentes';

  @override
  String get searchRecentClearButton => 'Tout effacer';

  @override
  String get searchRecentEmpty =>
      'Cherchez des titres, albums, artistes et playlists. Vos recherches récentes restent sur cet appareil.';

  @override
  String get searchFailureOffline =>
      'Vous êtes hors connexion. La recherche dans le catalogue nécessite une connexion.';

  @override
  String get searchFailureUnavailable =>
      'YouTube Music ne répond pas. Réessayez dans un instant.';

  @override
  String get searchFailureSignedOut =>
      'Votre session a pris fin. Reconnectez-vous pour rechercher.';

  @override
  String get searchFailureUnexpected =>
      'La recherche n\'a pas abouti. Réessayez.';

  @override
  String get searchRetryButton => 'Réessayer';

  @override
  String get searchDetailsSeparator => ' · ';

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
      zero: 'Aucun résultat',
    );
    return '$_temp0';
  }

  @override
  String get searchSuggestionsLabel => 'Suggestions';

  @override
  String searchSuggestionRecent(String query) {
    return '$query, recherche récente';
  }

  @override
  String searchRecentForgetButton(String query) {
    return 'Retirer « $query » des recherches récentes';
  }

  @override
  String durationMinutesSeconds(String minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String get playerPlayButton => 'Lire';

  @override
  String get playerPauseButton => 'Mettre en pause';

  @override
  String get playerPreviousButton => 'Titre précédent';

  @override
  String get playerNextButton => 'Titre suivant';

  @override
  String get playerSeekLabel => 'Position dans le titre';

  @override
  String get playerLoadingLabel => 'Chargement du titre';

  @override
  String get playerFailureUnavailable => 'Ce titre ne peut pas être lu.';

  @override
  String get playerFailureOffline =>
      'Vous êtes hors connexion. Ce titre nécessite une connexion.';

  @override
  String get playerFailureBlocked =>
      'YouTube limite les demandes pour le moment. Réessayez plus tard.';

  @override
  String get playerFailureUnsupported =>
      'La lecture est disponible dans l\'app installée.';

  @override
  String get playerFailureUnexpected => 'Ce titre n\'a pas pu être lu.';

  @override
  String playerNowPlaying(String title) {
    return 'Lecture de $title';
  }

  @override
  String playerPositionValue(String position, String duration) {
    return '$position sur $duration';
  }

  @override
  String get playerQueueButtonLabel => 'File d\'attente';

  @override
  String get queueTitle => 'File d\'attente';

  @override
  String get queueNowPlaying => 'En cours';

  @override
  String get queueUpNext => 'À suivre';

  @override
  String get queueNothingNext => 'Aucun titre après celui-ci.';

  @override
  String get queueEmpty => 'Rien en lecture';

  @override
  String get queueEmptyHint =>
      'Choisissez un titre dans la recherche pour lancer l\'écoute.';

  @override
  String get queueShuffleLabel => 'Lecture aléatoire';

  @override
  String get queueRepeatOff => 'Répétition : désactivée';

  @override
  String get queueRepeatAll => 'Répétition : la file';

  @override
  String get queueRepeatOne => 'Répétition : le titre';

  @override
  String queueTrackActions(String title) {
    return 'Autres actions pour $title';
  }

  @override
  String get queueMoveUp => 'Monter';

  @override
  String get queueMoveDown => 'Descendre';

  @override
  String get queueRemove => 'Retirer de la file';

  @override
  String get trackPlayNext => 'Lire ensuite';

  @override
  String get trackAddToQueue => 'Ajouter à la file';

  @override
  String get trackLike => 'J\'aime';

  @override
  String get trackUnlike => 'Retirer des titres aimés';

  @override
  String queueAddedNext(String title) {
    return '$title sera lu ensuite';
  }

  @override
  String queueAdded(String title) {
    return '$title ajouté à la file';
  }

  @override
  String queueRemoved(String title) {
    return '$title retiré de la file';
  }

  @override
  String get playerNotificationChannel => 'Lecture';

  @override
  String get playerLikeButton => 'J\'aime';

  @override
  String playerOpenFullScreen(String title, String artists) {
    return 'Ouvrir le lecteur, $title, $artists';
  }

  @override
  String get playerMinimize => 'Réduire le lecteur';

  @override
  String get languageNativeName => 'Français';

  @override
  String get settingsOpenButton => 'Paramètres';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsLanguageTitle => 'Langue';

  @override
  String get settingsLanguageSystem => 'Langue du système';

  @override
  String get settingsThemeTitle => 'Thème';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsThemeHighContrast => 'Contraste élevé';

  @override
  String get settingsReduceMotion => 'Réduire les animations';

  @override
  String get settingsReduceMotionDetail =>
      'Les panneaux et les pages apparaissent sans mouvement, quel que soit le réglage de l\'appareil.';

  @override
  String get settingsContinueWithRadio => 'Continuer avec une radio';

  @override
  String get settingsContinueWithRadioDetail =>
      'Quand la file est finie, des titres proches du dernier s’enchaînent. Nécessite une connexion.';

  @override
  String get settingsAudioQualityTitle => 'Qualité audio';

  @override
  String get settingsAudioQualityDetail =>
      'S\'applique à partir du titre suivant.';

  @override
  String get settingsAudioQualityUnmetered => 'En Wi-Fi';

  @override
  String get settingsAudioQualityMobile => 'En données mobiles';

  @override
  String get settingsAudioQualityLow => 'Basse (économise les données)';

  @override
  String get settingsAudioQualityNormal => 'Normale';

  @override
  String get settingsAudioQualityHigh => 'Haute';

  @override
  String get catalogPageLoading => 'Chargement';

  @override
  String get catalogPageNotFound =>
      'Cette page n\'existe plus sur YouTube Music.';

  @override
  String get catalogPageOffline =>
      'Vous êtes hors connexion. Cette page nécessite une connexion.';

  @override
  String get catalogPageSignedOut =>
      'Votre session a pris fin. Reconnectez-vous pour ouvrir cette page.';

  @override
  String get catalogPageUnexpected =>
      'Cette page n\'a pas pu s\'ouvrir. Réessayez.';

  @override
  String get albumPlayButton => 'Lire';

  @override
  String albumOpenArtist(String name) {
    return 'Ouvrir la page de $name';
  }

  @override
  String get artistTopTracksTitle => 'Titres populaires';

  @override
  String get artistAlbumsTitle => 'Albums';

  @override
  String get artistSinglesTitle => 'Singles et EP';

  @override
  String get trackGoToAlbum => 'Voir l\'album';

  @override
  String get trackGoToArtist => 'Voir l\'artiste';

  @override
  String get trackGoToArtists => 'Voir les artistes';

  @override
  String get trackArtistsTitle => 'Artistes';

  @override
  String trackGoToArtistNamed(String name) {
    return 'Voir l\'artiste $name';
  }

  @override
  String get catalogShowMore => 'Tout afficher';

  @override
  String get catalogShowLess => 'Afficher moins';

  @override
  String get artistAboutTitle => 'À propos';

  @override
  String get catalogReadMore => 'Lire la suite';

  @override
  String get catalogReadLess => 'Réduire';

  @override
  String get libraryOpenButton => 'Bibliothèque';

  @override
  String get libraryTitle => 'Bibliothèque';

  @override
  String get librarySyncButton => 'Synchroniser la bibliothèque';

  @override
  String get librarySaveButton => 'Enregistrer dans la bibliothèque';

  @override
  String get libraryAlbumsTab => 'Albums';

  @override
  String get libraryArtistsTab => 'Artistes';

  @override
  String get libraryNoAlbums =>
      'Aucun album enregistré. Enregistrez-en un depuis sa page.';

  @override
  String get libraryNoArtists =>
      'Aucun artiste enregistré. Enregistrez-en un depuis sa page.';

  @override
  String get libraryRemoveSaved => 'Retirer de la bibliothèque';

  @override
  String get libraryFilterLabel => 'Filtrer la bibliothèque';

  @override
  String librarySortButton(String order) {
    return 'Trier : $order';
  }

  @override
  String get librarySortRecent => 'Plus récents';

  @override
  String get librarySortTitle => 'Titre, de A à Z';

  @override
  String get librarySortCreator => 'Artiste, de A à Z';

  @override
  String libraryNoMatch(String query) {
    return 'Rien ne correspond à « $query ».';
  }

  @override
  String get libraryPlaylistsTab => 'Playlists';

  @override
  String get librarySyncing => 'Synchronisation de votre bibliothèque…';

  @override
  String librarySyncedAt(String date) {
    return 'Synchronisée le $date';
  }

  @override
  String libraryOfflineSince(String date) {
    return 'Hors connexion. Bibliothèque du $date.';
  }

  @override
  String libraryStaleSince(String date) {
    return 'Synchronisation impossible. Bibliothèque du $date.';
  }

  @override
  String get libraryFirstSyncOffline =>
      'Hors connexion. Votre bibliothèque apparaîtra au retour du réseau.';

  @override
  String get libraryFirstSyncFailed =>
      'Votre bibliothèque n\'a pas pu être chargée. Réessayez.';

  @override
  String get libraryNoPlaylists => 'Aucune playlist pour l\'instant.';

  @override
  String get libraryNoLikedTracks => 'Aucun titre aimé pour l\'instant.';

  @override
  String libraryTrackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres',
      one: '1 titre',
      zero: 'Aucun titre',
    );
    return '$_temp0';
  }

  @override
  String get libraryVisibilityPublic => 'Publique';

  @override
  String get libraryVisibilityUnlisted => 'Non répertoriée';

  @override
  String get libraryVisibilityPrivate => 'Privée';

  @override
  String get playlistSyncButton => 'Synchroniser la playlist';

  @override
  String get playlistSyncing => 'Synchronisation de la playlist…';

  @override
  String playlistOfflineSince(String date) {
    return 'Hors connexion. Playlist du $date.';
  }

  @override
  String playlistStaleSince(String date) {
    return 'Synchronisation impossible. Playlist du $date.';
  }

  @override
  String get playlistFirstSyncOffline =>
      'Hors connexion. Cette playlist apparaîtra au retour du réseau.';

  @override
  String get playlistFirstSyncFailed =>
      'Cette playlist n\'a pas pu être chargée. Réessayez.';

  @override
  String get playlistNotFound => 'Cette playlist n\'existe plus.';

  @override
  String get playlistNoTracks => 'Cette playlist ne contient aucun titre.';

  @override
  String get playlistPlayButton => 'Lire';

  @override
  String get playlistShuffleButton => 'Aléatoire';

  @override
  String get offlineBanner =>
      'Hors connexion. Seul le contenu gardé sur cet appareil est disponible.';

  @override
  String get offlineBackOnline => 'De nouveau en ligne';

  @override
  String get pendingChangesTitle => 'Modifications à synchroniser';

  @override
  String pendingChangesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications en attente',
      one: '1 modification en attente',
    );
    return '$_temp0';
  }

  @override
  String pendingChangesFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications non synchronisées',
      one: '1 modification non synchronisée',
    );
    return '$_temp0';
  }

  @override
  String get pendingChangesEmpty => 'Tout est synchronisé.';

  @override
  String get pendingChangesOfflineHint =>
      'Hors connexion. Elles partiront au retour du réseau.';

  @override
  String pendingChangeLike(String title) {
    return 'Aimer « $title »';
  }

  @override
  String pendingChangeUnlike(String title) {
    return 'Retirer « $title » des titres aimés';
  }

  @override
  String get pendingChangeUnknown => 'Modification illisible';

  @override
  String get pendingChangeWaitingStatus => 'En attente d\'envoi';

  @override
  String pendingChangeRetryAt(String time) {
    return 'Prochain essai à $time';
  }

  @override
  String get pendingChangeFailedStatus =>
      'Refusée par votre compte : non synchronisée';

  @override
  String get pendingChangeRetry => 'Réessayer';

  @override
  String get pendingChangeForget => 'Oublier';

  @override
  String get pendingChangeForgotten =>
      'Modification oubliée. Votre compte garde sa version.';

  @override
  String get playlistFormName => 'Nom';

  @override
  String get playlistFormDescription => 'Description';

  @override
  String get playlistFormVisibility => 'Visibilité';

  @override
  String get playlistFormPublicDetail =>
      'Tout le monde peut la trouver et l\'écouter';

  @override
  String get playlistFormUnlistedDetail =>
      'Seules les personnes qui ont son lien peuvent la voir';

  @override
  String get playlistFormPrivateDetail => 'Visible par vous uniquement';

  @override
  String get playlistFormImage => 'Image';

  @override
  String get playlistFormImagePreview => 'Image choisie pour la playlist';

  @override
  String get playlistFormChooseImage => 'Choisir une image';

  @override
  String get playlistFormRemoveImage => 'Retirer l\'image choisie';

  @override
  String get playlistFormCreate => 'Créer la playlist';

  @override
  String get playlistFormSave => 'Enregistrer';

  @override
  String get playlistTitleEmpty => 'Donnez un nom à la playlist.';

  @override
  String get playlistTitleTooLong => '150 caractères au plus.';

  @override
  String get playlistDescriptionTooLong => '5 000 caractères au plus.';

  @override
  String get playlistHtmlTag => 'Les balises HTML ne sont pas permises.';

  @override
  String get playlistImageFormat => 'Choisissez une image PNG ou JPEG.';

  @override
  String get playlistImageTooLarge => 'Choisissez une image de 2 Mo au plus.';

  @override
  String get playlistImageNotSquare => 'Choisissez une image carrée.';

  @override
  String get dialogClose => 'Fermer';

  @override
  String get libraryCreatePlaylist => 'Créer une playlist';

  @override
  String get playlistCreateTitle => 'Nouvelle playlist';

  @override
  String get libraryPlaylistNotSynced => 'Pas encore synchronisée';

  @override
  String pendingChangeCreatePlaylist(String title) {
    return 'Créer la playlist « $title »';
  }

  @override
  String playlistCreatedAnnouncement(String title) {
    return 'Playlist « $title » créée. Elle sera synchronisée dès que possible.';
  }

  @override
  String get playlistCropTitle => 'Recadrer l\'image';

  @override
  String get playlistCropArea =>
      'Image à recadrer. Faites-la glisser pour la déplacer ; pincez ou faites défiler pour zoomer.';

  @override
  String get playlistCropMoveLeft => 'Déplacer l\'image vers la gauche';

  @override
  String get playlistCropMoveRight => 'Déplacer l\'image vers la droite';

  @override
  String get playlistCropMoveUp => 'Déplacer l\'image vers le haut';

  @override
  String get playlistCropMoveDown => 'Déplacer l\'image vers le bas';

  @override
  String get playlistCropZoomIn => 'Agrandir';

  @override
  String get playlistCropZoomOut => 'Réduire';

  @override
  String get playlistCropConfirm => 'Utiliser cette image';

  @override
  String get playlistEditAction => 'Modifier';

  @override
  String get playlistEditTitle => 'Modifier la playlist';

  @override
  String playlistEditedMessage(String title) {
    return 'Playlist « $title » enregistrée.';
  }

  @override
  String get playlistDeleteAction => 'Supprimer';

  @override
  String get playlistDeleteTitle => 'Supprimer cette playlist ?';

  @override
  String playlistDeleteMessage(String title) {
    return '« $title » sera supprimée de votre compte YouTube, sur tous vos appareils. C\'est définitif.';
  }

  @override
  String playlistDeletedMessage(String title) {
    return 'Playlist « $title » supprimée.';
  }

  @override
  String pendingChangeUpdatePlaylist(String title) {
    return 'Modifier la playlist « $title »';
  }

  @override
  String pendingChangeDeletePlaylist(String title) {
    return 'Supprimer la playlist « $title »';
  }

  @override
  String get trackAddToPlaylist => 'Ajouter à une playlist';

  @override
  String get playlistChoiceNone => 'Créez-en une depuis votre bibliothèque.';

  @override
  String playlistTrackAdded(String track, String playlist) {
    return '« $track » ajouté à « $playlist ».';
  }

  @override
  String playlistTrackAlreadyThere(String track, String playlist) {
    return '« $track » est déjà dans « $playlist ».';
  }

  @override
  String pendingChangeAddToPlaylist(String track, String playlist) {
    return 'Ajouter « $track » à « $playlist »';
  }

  @override
  String get playlistRemoveTrack => 'Retirer de la playlist';

  @override
  String playlistTrackRemoved(String track, String playlist) {
    return '« $track » retiré de « $playlist ».';
  }

  @override
  String playlistTrackMoved(String track, int position, int total) {
    return '« $track » est maintenant le numéro $position sur $total.';
  }

  @override
  String pendingChangeRemoveFromPlaylist(String track, String playlist) {
    return 'Retirer « $track » de « $playlist »';
  }

  @override
  String pendingChangeMoveInPlaylist(String track, String playlist) {
    return 'Déplacer « $track » dans « $playlist »';
  }

  @override
  String get playlistArrangeAction => 'Modifier les titres';

  @override
  String playlistSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres sélectionnés',
      one: '1 titre sélectionné',
      zero: 'Aucun titre sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get playlistArrangeSave => 'Valider';

  @override
  String get playlistRemoveSelection => 'Supprimer la sélection';

  @override
  String playlistRemoveOne(String track) {
    return 'Retirer « $track »';
  }

  @override
  String playlistRemoveTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retirer $count titres ?',
      one: 'Retirer ce titre ?',
    );
    return '$_temp0';
  }

  @override
  String playlistRemoveMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ils quitteront la playlist quand vous validerez.',
      one: 'Il quittera la playlist quand vous validerez.',
    );
    return '$_temp0';
  }

  @override
  String get playlistRemoveConfirm => 'Retirer';

  @override
  String get playlistSelectionActions => 'Autres actions pour la sélection';

  @override
  String get playlistSelectAll => 'Tout sélectionner';

  @override
  String get playlistLikeSelection => 'Tout aimer';

  @override
  String get playlistUnlikeSelection => 'Ne plus aimer';

  @override
  String get playlistSelectionLiked => 'Titres aimés.';

  @override
  String get playlistSelectionUnliked => 'Titres retirés des titres aimés.';

  @override
  String get playlistAddSelection => 'Ajouter à des playlists';

  @override
  String get playlistAddConfirm => 'Ajouter';

  @override
  String playlistSelectionAdded(String playlists) {
    return 'Ajoutés à $playlists.';
  }

  @override
  String playlistSelectionAlreadyThere(String playlists) {
    return 'Déjà dans $playlists.';
  }

  @override
  String get playlistDiscardTitle => 'Abandonner vos changements ?';

  @override
  String get playlistDiscardMessage =>
      'Les titres déplacés ou retirés reprendront leur place.';

  @override
  String get playlistDiscardConfirm => 'Abandonner';

  @override
  String get trackDownload => 'Télécharger';

  @override
  String get trackDownloadCancel => 'Annuler le téléchargement';

  @override
  String get trackDownloadRemove => 'Supprimer le téléchargement';

  @override
  String downloadsStarted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres à télécharger',
      one: '1 titre à télécharger',
    );
    return '$_temp0';
  }

  @override
  String downloadsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count téléchargements supprimés',
      one: '1 téléchargement supprimé',
    );
    return '$_temp0';
  }

  @override
  String get downloadOffline =>
      'Vous êtes hors connexion : télécharger demande du réseau.';

  @override
  String get downloadUnsupported =>
      'Les téléchargements ne sont pas disponibles dans le navigateur. Utilisez l’application sur un téléphone ou un ordinateur pour écouter hors connexion.';

  @override
  String get downloadUnavailable =>
      'L’espace de votre compte sur cet appareil n’est pas ouvert. Réessayez dans un instant.';

  @override
  String get downloadStatusDone => 'Téléchargé';

  @override
  String get downloadStatusWaiting => 'En attente de téléchargement';

  @override
  String downloadStatusProgress(int percent) {
    return 'Téléchargement, $percent %';
  }

  @override
  String get downloadStatusFailed => 'Échec du téléchargement';

  @override
  String get downloadAllButton => 'Télécharger';

  @override
  String downloadAllCancel(int done, int total) {
    return 'Annuler le téléchargement ($done/$total)';
  }

  @override
  String get downloadAllRemove => 'Supprimer les téléchargements';

  @override
  String downloadAllRemoveMessage(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres de « $title » ne se liront',
      one: '1 titre de « $title » ne se lira',
    );
    return '$_temp0 plus hors connexion.';
  }

  @override
  String get libraryDownloadsTab => 'Téléchargements';

  @override
  String get libraryNoDownloads =>
      'Aucun téléchargement. Choisissez « Télécharger » dans le menu d’un titre, ou sur la page d’un album ou d’une playlist.';

  @override
  String get settingsDownloadsTitle => 'Téléchargements';

  @override
  String get settingsDownloadWifiOnly => 'Télécharger en Wi-Fi uniquement';

  @override
  String get settingsDownloadWifiOnlyDetail =>
      'Les téléchargements attendent le Wi-Fi ou l\'Ethernet, pour épargner votre forfait.';

  @override
  String get settingsDownloadQuality => 'Qualité des téléchargements';

  @override
  String get settingsDownloadLyrics =>
      'Télécharger les paroles avec les titres';

  @override
  String get settingsDownloadLyricsDetail =>
      'Pour les lire sans réseau. Les paroles déjà téléchargées restent avec leur titre.';

  @override
  String get settingsDownloadQualityDetail =>
      'S\'applique aux prochains téléchargements, sur tout réseau.';

  @override
  String get downloadStatusNoRoom =>
      'Non téléchargé : limite de stockage atteinte';

  @override
  String downloadStorageUsed(String size) {
    return '$size utilisés';
  }

  @override
  String downloadStorageUsedOf(String size, String limit) {
    return '$size utilisés sur $limit';
  }

  @override
  String downloadsNoRoom(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres ne tiennent',
      one: '1 titre ne tient',
    );
    return '$_temp0 pas sous la limite de stockage. Relevez-la dans les réglages ou supprimez des téléchargements, puis téléchargez à nouveau.';
  }

  @override
  String get downloadsRemoveAll => 'Supprimer tous les téléchargements';

  @override
  String downloadsRemoveAllMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres seront supprimés',
      one: '1 titre sera supprimé',
    );
    return '$_temp0 de cet appareil, téléchargements en cours compris. Votre bibliothèque ne change pas.';
  }

  @override
  String get settingsDownloadStorage => 'Espace occupé par les téléchargements';

  @override
  String get settingsDownloadQuota => 'Limite de stockage';

  @override
  String get settingsDownloadQuotaDetail =>
      'Une fois la limite atteinte, un nouveau téléchargement remplace ceux que vous avez écoutés le moins récemment.';

  @override
  String get settingsDownloadQuotaNone => 'Sans limite';

  @override
  String get settingsDownloadQuotaLower => 'Baisser la limite de stockage ?';

  @override
  String settingsDownloadQuotaLowerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count téléchargements seront supprimés',
      one: '1 téléchargement sera supprimé',
    );
    return '$_temp0 de cet appareil, en commençant par les moins récemment écoutés.';
  }

  @override
  String get settingsDownloadQuotaLowerConfirm => 'Baisser et supprimer';

  @override
  String downloadsSectionActive(int count) {
    return 'En cours ($count)';
  }

  @override
  String downloadsSectionFailed(int count) {
    return 'En échec ($count)';
  }

  @override
  String downloadsSectionDone(int count) {
    return 'Téléchargés ($count)';
  }

  @override
  String get downloadNoticeChannel => 'Téléchargements';

  @override
  String downloadNoticeRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Téléchargement de $count titres',
      one: 'Téléchargement d’1 titre',
    );
    return '$_temp0';
  }

  @override
  String downloadNoticeProgress(int done, int total, int percent) {
    return '$done sur $total · $percent %';
  }

  @override
  String downloadNoticeDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres téléchargés',
      one: '1 titre téléchargé',
      zero: 'Aucun titre téléchargé',
    );
    return '$_temp0';
  }

  @override
  String get downloadNoticeReady => 'Prêts à écouter hors connexion.';

  @override
  String downloadNoticeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en échec : touchez pour les voir.',
      one: '1 en échec : touchez pour le voir.',
    );
    return '$_temp0';
  }

  @override
  String searchLocalResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats sur cet appareil',
      one: '1 résultat sur cet appareil',
      zero: 'Aucun résultat sur cet appareil',
    );
    return '$_temp0';
  }

  @override
  String get searchLocalNotice =>
      'Vous êtes hors connexion : seuls votre bibliothèque et vos téléchargements sont parcourus.';

  @override
  String get searchLocalNoResultHint =>
      'Tout le catalogue sera parcouru au retour de la connexion.';

  @override
  String get likedPlaylistTitle => 'Titres aimés';

  @override
  String get likedPlaylistKind => 'Playlist automatique';

  @override
  String get listeningNoticeTitle => 'Vos données restent sur cet appareil';

  @override
  String get listeningNoticeDevice =>
      'Votre bibliothèque, vos recherches récentes et vos téléchargements sont gardés ici, chiffrés, dans un espace propre à votre compte. Le serveur du projet n\'en garde rien. Google reçoit seulement ce qu\'il faut pour utiliser votre compte et lire la musique.';

  @override
  String get listeningNoticeHistoryTitle =>
      'Voulez-vous un historique d\'écoute ?';

  @override
  String get listeningNoticeHistory =>
      'Pour calculer vos statistiques, l\'app peut noter chaque titre écouté, ses artistes, quand et combien de temps. Cet historique reste sur cet appareil, par défaut pour l\'année en cours et la précédente : il n\'est envoyé ni au serveur du projet, ni à YouTube. Vous pourrez changer d\'avis dans les paramètres.';

  @override
  String get listeningNoticeAllow => 'Enregistrer mon historique';

  @override
  String get listeningNoticeRefuse => 'Ne pas enregistrer';

  @override
  String get settingsListeningTitle => 'Historique d\'écoute';

  @override
  String get settingsListeningRecord =>
      'Enregistrer mon historique d\'écoute dans l\'app';

  @override
  String get settingsListeningRecordDetail =>
      'Pour vos statistiques. Il reste sur cet appareil, pour ce compte.';

  @override
  String get listeningStopTitle => 'Arrêter l\'enregistrement ?';

  @override
  String get listeningStopMessage =>
      'Vos prochaines écoutes ne compteront plus dans vos statistiques.';

  @override
  String get listeningStopConfirm => 'Arrêter';

  @override
  String get listeningStopErase =>
      'Supprimer aussi l\'historique déjà enregistré';

  @override
  String get listeningStopEraseDetail => 'La suppression est définitive.';

  @override
  String get listeningErased => 'Historique d\'écoute supprimé';

  @override
  String get listeningEraseFailed =>
      'L\'enregistrement est arrêté, mais une partie de votre demande a échoué. Réessayez dans les paramètres.';

  @override
  String get listeningChoiceNotSaved =>
      'Votre choix n\'a pas pu être enregistré : il vaut jusqu\'à la fermeture de l\'app ou à la déconnexion.';

  @override
  String get listeningExportTitle => 'Exporter mes données d\'écoute';

  @override
  String get listeningExportDetail =>
      'Votre historique et vos statistiques, dans un fichier à vous';

  @override
  String get listeningExportWarning =>
      'Vous choisissez où enregistrer le fichier. Il n\'est pas chiffré : toute personne qui peut l\'ouvrir y lit vos écoutes.';

  @override
  String get listeningExportJson => 'Tout (JSON)';

  @override
  String get listeningExportJsonDetail =>
      'Complet, à garder ou à utiliser dans une autre application';

  @override
  String get listeningExportListens => 'Historique (CSV)';

  @override
  String get listeningExportListensDetail =>
      'Une ligne par écoute, pour un tableur';

  @override
  String get listeningExportStats => 'Statistiques (CSV)';

  @override
  String get listeningExportStatsDetail =>
      'Minutes et classements de chaque année, pour un tableur';

  @override
  String get listeningExportSaved => 'Fichier enregistré';

  @override
  String get listeningExportEmpty => 'Il n\'y a encore rien à exporter';

  @override
  String get listeningExportFailed =>
      'Le fichier n\'a pas pu être enregistré. Réessayez, ou choisissez un autre emplacement.';

  @override
  String get listeningHistoryTitle => 'Mes écoutes';

  @override
  String get listeningHistoryDetail =>
      'Voir ce qui est enregistré, supprimer une écoute ou une année';

  @override
  String get listeningHistoryEmpty => 'Aucune écoute enregistrée';

  @override
  String get listeningHistoryFailed => 'Vos écoutes n\'ont pas pu être lues.';

  @override
  String get listeningHistoryLoading => 'Chargement de vos écoutes';

  @override
  String get listeningDeleteOne => 'Supprimer cette écoute';

  @override
  String get listeningDeleteOneTitle => 'Supprimer cette écoute ?';

  @override
  String listeningDeleteOneMessage(String title, String moment) {
    return '« $title », $moment. Elle ne comptera plus dans vos statistiques. C\'est définitif.';
  }

  @override
  String get listeningOneDeleted => 'Écoute supprimée';

  @override
  String listeningDeleteYear(String year) {
    return 'Supprimer les écoutes de $year';
  }

  @override
  String listeningDeleteYearMessage(String year) {
    return 'Tout ce que vous avez écouté en $year quittera votre historique et vos statistiques. C\'est définitif.';
  }

  @override
  String listeningYearDeleted(String year) {
    return 'Écoutes de $year supprimées';
  }

  @override
  String get listeningDeleteFailed => 'La suppression a échoué. Réessayez.';

  @override
  String get listeningRetentionTitle =>
      'Durée de conservation de l\'historique';

  @override
  String get listeningRetentionDetail =>
      'Les écoutes plus anciennes sont supprimées de cet appareil, avec leurs statistiques et leur rétrospective. Si vous ne revenez plus sur ce compte, toutes ses données sur cet appareil, téléchargements compris, sont supprimées après 1, 2 ou 5 ans, selon votre choix.';

  @override
  String get listeningRetentionOne => 'L\'année en cours seulement';

  @override
  String get listeningRetentionTwo => 'L\'année en cours et la précédente';

  @override
  String get listeningRetentionFive =>
      'L\'année en cours et les quatre précédentes';

  @override
  String get listeningRetentionShorter => 'Garder moins d\'historique ?';

  @override
  String listeningRetentionShorterMessage(String year) {
    return 'Les écoutes d\'avant $year seront supprimées de cet appareil, avec leurs statistiques et leur rétrospective. C\'est définitif.';
  }

  @override
  String get listeningRetentionNotSaved =>
      'Votre choix n\'a pas pu être enregistré. Réessayez.';

  @override
  String get listeningRetentionNotErased =>
      'Votre choix est enregistré, mais les écoutes plus anciennes n\'ont pas encore pu être supprimées : elles le seront à la prochaine ouverture de l\'app.';

  @override
  String get otherSessionsTitle => 'Autres sessions sur cet appareil';

  @override
  String get otherSession => 'Autre session';

  @override
  String otherSessionDetail(String date, String size) {
    return 'Dernière utilisation : $date · $size';
  }

  @override
  String otherSessionDelete(String date) {
    return 'Supprimer les données de la session utilisée le $date';
  }

  @override
  String get otherSessionDeleteTitle =>
      'Supprimer les données de cette session ?';

  @override
  String get otherSessionDeleteMessage =>
      'Son historique, ses statistiques, ses téléchargements et ses modifications pas encore envoyées seront supprimés de cet appareil, quel que soit leur propriétaire. Le compte YouTube n\'est pas touché. C\'est définitif.';

  @override
  String get otherSessionDeleted => 'Données de la session supprimées';

  @override
  String get listeningEraseTitle => 'Supprimer l\'historique enregistré';

  @override
  String get listeningEraseMessage =>
      'Toutes les écoutes gardées sur cet appareil pour ce compte seront supprimées. C\'est définitif.';

  @override
  String get listeningEraseConfirm => 'Supprimer';

  @override
  String get statsTitle => 'Mes statistiques';

  @override
  String statsYearTitle(String year) {
    return 'Mes statistiques de $year';
  }

  @override
  String statsMinutes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString minutes écoutées',
      one: '1 minute écoutée',
      zero: '0 minute écoutée',
    );
    return '$_temp0';
  }

  @override
  String statsSince(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Enregistré depuis le $dateString';
  }

  @override
  String get statsRecordingOff =>
      'L\'enregistrement est arrêté : vos nouvelles écoutes ne comptent plus.';

  @override
  String get statsTopArtists => 'Top artistes';

  @override
  String get statsTopTracks => 'Top titres';

  @override
  String statsArtistMinutes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString min',
      zero: 'Moins d\'une minute',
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
      other: '$countString écoutes',
      one: '1 écoute',
    );
    return '$_temp0';
  }

  @override
  String get statsNoTopTracks =>
      'Un titre entre au classement après 30 secondes d\'écoute.';

  @override
  String get statsEmptyTitle => 'Aucune écoute cette année pour l\'instant';

  @override
  String get statsEmptyDetail =>
      'Lancez un titre : vos statistiques apparaîtront ici.';

  @override
  String get statsOffTitle => 'L\'historique d\'écoute est désactivé';

  @override
  String get statsOffDetail =>
      'Activez-le dans les paramètres pour avoir des statistiques. Il reste sur cet appareil.';

  @override
  String get statsOpenSettings => 'Ouvrir les paramètres';

  @override
  String get statsUnavailable =>
      'Les statistiques ne sont pas disponibles ici : rien n\'est gardé sur cet appareil.';

  @override
  String get statsFailed => 'Les statistiques n\'ont pas pu être lues.';

  @override
  String get statsLoading => 'Calcul des statistiques';

  @override
  String get settingsOpenStats => 'Voir les statistiques';

  @override
  String get statsYearChoice => 'Année';

  @override
  String get retrospectiveTitle => 'Mon année en musique';

  @override
  String retrospectiveYearTitle(String year) {
    return 'Mon année $year en musique';
  }

  @override
  String retrospectiveTooSoon(String year) {
    return 'La rétrospective de $year sera disponible à partir du 1er décembre $year.';
  }

  @override
  String retrospectiveEmpty(String year) {
    return 'Aucune écoute gardée pour $year';
  }

  @override
  String get retrospectiveNoArtists =>
      'Les artistes de vos titres ne sont pas connus.';

  @override
  String retrospectiveRank(int rank, String name) {
    return '$rank. $name';
  }

  @override
  String get retrospectivePrevious => 'Carte précédente';

  @override
  String get retrospectiveNext => 'Carte suivante';

  @override
  String retrospectivePosition(int card, int total) {
    return '$card sur $total';
  }

  @override
  String retrospectivePositionLabel(int card, int total, String title) {
    return 'Carte $card sur $total : $title';
  }

  @override
  String get lyricsTitle => 'Paroles';

  @override
  String get lyricsLoading => 'Chargement des paroles';

  @override
  String get lyricsNone => 'Pas de paroles pour ce titre.';

  @override
  String get lyricsOffline =>
      'Vous êtes hors connexion. Les paroles nécessitent une connexion.';

  @override
  String get lyricsSignedOut =>
      'Votre session a pris fin. Reconnectez-vous pour lire les paroles.';

  @override
  String get lyricsUnexpected =>
      'Les paroles n\'ont pas pu être chargées. Réessayez.';

  @override
  String get lyricsFollow => 'Suivre la musique';

  @override
  String get lyricsPlayFromHere => 'écouter à partir d\'ici';

  @override
  String get radioStart => 'Lancer la radio';

  @override
  String radioStarting(String name) {
    return 'Radio à partir de $name…';
  }

  @override
  String get radioOffline =>
      'Vous êtes hors connexion. Lancer une radio nécessite une connexion.';

  @override
  String radioNone(String name) {
    return 'Il n\'y a pas de radio pour $name.';
  }

  @override
  String get radioSignedOut =>
      'Votre session a pris fin. Reconnectez-vous pour lancer une radio.';

  @override
  String get radioUnexpected => 'La radio n\'a pas pu être lancée. Réessayez.';

  @override
  String get sideNavigationLabel => 'Navigation';
}
