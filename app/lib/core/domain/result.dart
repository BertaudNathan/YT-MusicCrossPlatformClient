import 'package:ytmusic_client/core/domain/failure.dart';

/// Résultat d'une opération qui peut échouer, à la place des exceptions dans
/// le flux métier.
sealed class Result<T, F extends Failure> {
  const new();

  /// Applique [onSuccess] ou [onFailure] selon le cas.
  R fold<R>(R Function(T value) onSuccess, R Function(F failure) onFailure) {
    return switch (this) {
      Success(:final value) => onSuccess(value),
      Err(:final failure) => onFailure(failure),
    };
  }
}

/// Opération réussie portant [value].
final class Success<T, F extends Failure> extends Result<T, F> {
  /// Crée un succès.
  const new(this.value);

  /// Valeur produite.
  final T value;
}

/// Opération échouée portant [failure].
final class Err<T, F extends Failure> extends Result<T, F> {
  /// Crée un échec.
  const new(this.failure);

  /// Raison de l'échec.
  final F failure;
}
