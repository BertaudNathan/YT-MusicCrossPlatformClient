import 'package:meta/meta.dart';

const _maxLength = 2048;
const _googleHosts = ['googleusercontent.com', 'ytimg.com', 'ggpht.com'];

/// Pochette d'un élément du catalogue : seulement une image servie par
/// Google en HTTPS, comme le contrat du serveur (securite.md, A10).
@immutable
final class ArtworkUrl {
  const new _(this.uri);

  /// Pochette valide, ou `null` : une pochette refusée ne fait pas échouer le
  /// résultat, qui s'affiche sans image.
  static ArtworkUrl? parse(String? raw) {
    if (raw == null || raw.length > _maxLength) return null;
    final uri = Uri.tryParse(raw);
    final isSafe =
        uri != null &&
        uri.scheme == 'https' &&
        uri.userInfo.isEmpty &&
        !uri.hasPort &&
        _googleHosts.any(
          (host) => uri.host == host || uri.host.endsWith('.$host'),
        );
    return isSafe ? ArtworkUrl._(uri) : null;
  }

  /// Adresse de l'image.
  final Uri uri;

  @override
  bool operator ==(Object other) => other is ArtworkUrl && other.uri == uri;

  @override
  int get hashCode => uri.hashCode;
}
