/// Place que les téléchargements d'un compte peuvent occuper sur l'appareil
/// (US-OFFLINE-04), en unités décimales comme les réglages de stockage.
enum DownloadQuota {
  unlimited(null),
  gb1(1000000000),
  gb2(2000000000),
  gb5(5000000000),
  gb10(10000000000),
  gb20(20000000000);

  new(this.bytes);

  /// Octets au plus ; `null` sans limite.
  final int? bytes;

  /// Limite nommée [raw], ou `null` si elle est inconnue.
  static DownloadQuota? parse(String raw) => values.asNameMap()[raw];
}
