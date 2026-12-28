import 'dart:typed_data';

import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';

/// Téléchargements d'un compte, gardés dans son espace (US-OFFLINE-02).
abstract interface class DownloadStore {
  /// Téléchargements, du dernier demandé au premier, à chaque changement.
  Stream<List<Download>> watch();

  /// Téléchargements en ce moment, dans le même ordre.
  Future<List<Download>> all();

  /// Ajoute [downloads], ou remplace ceux des mêmes titres.
  Future<void> save(List<Download> downloads);

  /// Change l'état d'un téléchargement ; sans effet s'il a été retiré.
  Future<void> mark(DownloadId id, DownloadStatus status);

  /// Note la lecture du titre [id] à [at], pour savoir quels titres céderont
  /// leur place (US-OFFLINE-04) ; sans effet s'il a été retiré.
  Future<void> markPlayed(DownloadId id, DateTime at);

  /// Oublie ces téléchargements, et les images qu'eux seuls montraient.
  Future<void> remove(Set<DownloadId> ids);
}

/// Images des titres téléchargés, gardées avec eux.
abstract interface class DownloadArtworks {
  /// Adresses des images gardées, à chaque changement.
  Stream<Set<Uri>> watch();

  /// Image gardée, ou `null`.
  Future<Uint8List?> imageOf(Uri uri);

  /// Garde l'image [uri].
  Future<void> keep(Uri uri, Uint8List image);
}
