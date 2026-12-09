import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/device_authorization.dart';
import 'package:ytmusic_client/features/auth/domain/device_sign_in_repository.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';

/// Demande un code de connexion à afficher.
final class StartDeviceSignIn {
  const new(this._repository);

  final DeviceSignInRepository _repository;

  Future<Result<DeviceAuthorization, SignInFailure>> call() =>
      _repository.requestCode();
}
