import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';

final _languagePattern = RegExp(r'^[a-z]{2,3}$');
final _countryPattern = RegExp(r'^[A-Z]{2}$');

/// Code de langue invalide (ISO 639) ou de pays invalide (ISO 3166-1 alpha-2).
final class InvalidLocaleFailure extends Failure {
  const new() : super('invalid_locale');
}

/// Langue de l'application, indépendante de Flutter (domaine en Dart pur).
@immutable
final class AppLocale {
  /// Locale connue et valide, réservée aux constantes du code.
  const new of(this.languageCode, [this.countryCode]);

  /// Valide et normalise des codes venant de l'extérieur (système,
  /// préférences).
  static Result<AppLocale, InvalidLocaleFailure> create(
    String languageCode,
    String? countryCode,
  ) {
    final language = languageCode.toLowerCase();
    final country = countryCode?.toUpperCase();
    final isValid =
        _languagePattern.hasMatch(language) &&
        (country == null || _countryPattern.hasMatch(country));
    return isValid
        ? Success(AppLocale.of(language, country))
        : const Err(InvalidLocaleFailure());
  }

  /// Code de langue ISO 639, en minuscules.
  final String languageCode;

  /// Code pays ISO 3166-1 alpha-2, en majuscules, ou `null`.
  final String? countryCode;

  @override
  bool operator ==(Object other) =>
      other is AppLocale &&
      other.languageCode == languageCode &&
      other.countryCode == countryCode;

  @override
  int get hashCode => Object.hash(languageCode, countryCode);

  @override
  String toString() =>
      countryCode == null ? languageCode : '${languageCode}_$countryCode';
}
