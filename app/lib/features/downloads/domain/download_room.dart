import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';

/// Titres à retirer de [kept], du moins récemment écouté au plus récent, pour
/// tenir sous [limit] octets avec [incoming] en plus (US-OFFLINE-04) ; un
/// titre jamais écouté compte depuis sa demande.
///
/// `null` si [incoming] ne peut pas tenir : seuls les titres demandés avant lui
/// lui cèdent la place, sinon une playlist trop grande s'effacerait elle-même.
Set<DownloadId>? evictionsFor(
  List<Download> kept, {
  required Map<DownloadId, int> sizes,
  required int? limit,
  Download? incoming,
}) {
  if (limit == null) return const {};
  int sizeOf(Download download) => sizes[download.id] ?? 0;
  var excess = (incoming == null ? 0 : sizeOf(incoming)) - limit;
  for (final download in kept) {
    excess += sizeOf(download);
  }
  final replaceable = [
    for (final download in kept)
      // Un titre sans audio ne libérerait rien.
      if (sizeOf(download) > 0 &&
          (incoming == null ||
              download.requestedAt.isBefore(incoming.requestedAt)))
        download,
  ]..sort((a, b) => a.lastUsedAt.compareTo(b.lastUsedAt));
  final evicted = <DownloadId>{};
  for (final download in replaceable) {
    if (excess <= 0) break;
    excess -= sizeOf(download);
    evicted.add(download.id);
  }
  return excess <= 0 ? evicted : null;
}
