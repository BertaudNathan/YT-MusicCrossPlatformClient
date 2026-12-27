import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/downloads/domain/download_transfers.dart';
import 'package:ytmusic_client/features/downloads/domain/download_vault.dart';

/// Transferts et fichiers chiffrés d'un compte.
typedef OpenedDownloads = ({DownloadTransfers transfers, DownloadVault vault});

/// Téléchargements selon la plateforme, choisis dans `main.dart`.
abstract interface class DownloadPlatform {
  /// Faux sur le web : quota du navigateur, pas de stockage sécurisé fiable
  /// (offline.md).
  bool get supported;

  /// Vrai si le système sait faire attendre le Wi-Fi aux transferts :
  /// Android et iOS seulement (US-OFFLINE-03).
  bool get waitsForWifi;

  /// Ouvre les téléchargements du compte de [space] ; `quality` est relue à
  /// chaque titre. `null` s'ils sont impossibles.
  Future<OpenedDownloads?> open(
    AccountSpace space,
    AccessTokenSource tokens,
    AudioQuality Function() quality,
  );

  /// Arrête tous les transferts et efface l'audio reçu pas encore chiffré.
  Future<void> sweep();
}

/// Aucun téléchargement : le web, et les tests.
final class NoDownloads implements DownloadPlatform {
  const new();

  @override
  bool get supported => false;

  @override
  bool get waitsForWifi => false;

  @override
  Future<OpenedDownloads?> open(
    AccountSpace space,
    AccessTokenSource tokens,
    AudioQuality Function() quality,
  ) async => null;

  @override
  Future<void> sweep() async {}
}
