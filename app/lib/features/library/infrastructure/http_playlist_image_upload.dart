import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/send_outcomes.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';

/// Envoie l'[image] de la playlist [id] (`PUT /v1/playlists/{id}/image`).
/// Refusée, elle n'est plus envoyée, mais reste montrée sur l'appareil : la
/// playlist, elle, est enregistrée.
Future<SendOutcome> sendPlaylistImage(
  Dio dio,
  LibraryId id,
  PlaylistImage image,
) async {
  try {
    await dio.put<void>(
      '/v1/playlists/${id.value}/image',
      data: image.bytes,
      options: Options(contentType: image.mimeType),
    );
  } on DioException catch (error) {
    final outcome = sendOutcomeOf(error);
    return outcome == SendOutcome.rejected ? SendOutcome.sent : outcome;
  }
  return SendOutcome.sent;
}
