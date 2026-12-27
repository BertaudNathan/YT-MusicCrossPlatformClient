import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';

/// Comment l'appareil télécharge (US-OFFLINE-03) : par défaut en Wi-Fi
/// seulement, pour ne rien décompter du forfait sans le vouloir, et dans la
/// meilleure qualité, l'écoute hors-ligne ne coûtant plus rien.
@immutable
final class DownloadSettings {
  /// Choix de l'utilisateur, ou ceux par défaut.
  const new({this.wifiOnly = true, this.quality = AudioQuality.high});

  /// Attendre un réseau sans compter les données (Wi-Fi, Ethernet).
  final bool wifiOnly;

  /// Qualité des titres téléchargés, quel que soit le réseau.
  final AudioQuality quality;

  /// Mêmes choix, en Wi-Fi seulement ou non.
  DownloadSettings withWifiOnly({required bool only}) =>
      DownloadSettings(wifiOnly: only, quality: quality);

  /// Mêmes choix, avec [quality].
  DownloadSettings withQuality(AudioQuality quality) =>
      DownloadSettings(wifiOnly: wifiOnly, quality: quality);

  @override
  bool operator ==(Object other) =>
      other is DownloadSettings &&
      other.wifiOnly == wifiOnly &&
      other.quality == quality;

  @override
  int get hashCode => Object.hash(wifiOnly, quality);
}
