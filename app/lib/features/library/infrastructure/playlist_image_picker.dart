import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Choix de l'image d'une playlist dans la galerie, ou le sélecteur de
/// fichiers sur ordinateur (ADR 0021). Sur mobile, l'image est réduite pour
/// tenir sous la limite de YouTube ; sans les données de lieu, qui ne sont
/// pas demandées.
final class PlaylistImagePicker {
  const new(this._picker);

  /// Plus grand côté gardé sur mobile, en pixels : assez pour l'affichage
  /// de YouTube, assez peu pour rester sous 2 Mo.
  static const double maxSide = 1200;

  /// Qualité de la réduction en JPEG, de 0 à 100.
  static const int quality = 85;

  final ImagePicker _picker;

  /// Octets de l'image choisie, ou `null` si le choix est abandonné ou si
  /// les photos ne peuvent pas être ouvertes (accès refusé).
  Future<Uint8List?> call() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: maxSide,
        maxHeight: maxSide,
        imageQuality: quality,
        requestFullMetadata: false,
      );
      return await file?.readAsBytes();
    } on PlatformException {
      return null;
    }
  }
}
