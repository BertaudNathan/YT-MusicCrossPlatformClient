import 'package:meta/meta.dart';

/// Débit audio demandé au serveur (US-PLAYER-05, ADR 0016).
enum AudioQuality {
  /// Environ 50 kbit/s : économise les données.
  low,

  /// Environ 70 kbit/s en Opus.
  normal,

  /// Le meilleur débit servi par YouTube.
  high;

  /// Qualité enregistrée sous ce nom, ou `null` si le nom est inconnu.
  static AudioQuality? parse(String raw) {
    for (final quality in values) {
      if (quality.name == raw) return quality;
    }
    return null;
  }
}

/// Réseau de l'appareil, du point de vue du forfait.
enum NetworkKind {
  /// Wi-Fi, Ethernet, ou réseau inconnu : sans compter les données.
  unmetered,

  /// Données mobiles seules : décomptées du forfait.
  mobile,
}

/// Qualité choisie pour chaque réseau ; par défaut, la meilleure sans
/// compter et une qualité moindre en données mobiles.
@immutable
final class AudioQualityChoices {
  /// Choix de l'utilisateur, ou ceux par défaut.
  const new({
    this.unmetered = AudioQuality.high,
    this.mobile = AudioQuality.normal,
  });

  /// En Wi-Fi ou Ethernet.
  final AudioQuality unmetered;

  /// En données mobiles.
  final AudioQuality mobile;

  /// Qualité à demander sur le réseau [network].
  AudioQuality on(NetworkKind network) => switch (network) {
    NetworkKind.unmetered => unmetered,
    NetworkKind.mobile => mobile,
  };

  /// Mêmes choix, avec [quality] en Wi-Fi.
  AudioQualityChoices withUnmetered(AudioQuality quality) =>
      AudioQualityChoices(unmetered: quality, mobile: mobile);

  /// Mêmes choix, avec [quality] en données mobiles.
  AudioQualityChoices withMobile(AudioQuality quality) =>
      AudioQualityChoices(unmetered: unmetered, mobile: quality);

  @override
  bool operator ==(Object other) =>
      other is AudioQualityChoices &&
      other.unmetered == unmetered &&
      other.mobile == mobile;

  @override
  int get hashCode => Object.hash(unmetered, mobile);
}
