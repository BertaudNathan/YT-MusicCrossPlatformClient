import 'dart:async';

import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/radios.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

import 'search_fakes.dart';

/// Radio de test : Get Lucky puis un titre proche.
final List<TrackResult> sampleRadio = [
  _track('5NV6Rdv1a3I', 'Get Lucky'),
  _track('35LrV-V-ORY', 'Lady'),
];

TrackResult _track(String id, String title) => TrackResult(
  id: idOf(CatalogKind.track, id),
  title: title,
  isVideo: false,
  artists: const [Credit('Modjo')],
);

/// Radios en mémoire : chaque demande attend [holds], s'il en reste, puis
/// rend la réponse prévue au moment de la demande.
final class FakeRadios implements Radios {
  Result<List<TrackResult>, SearchFailure> outcome = Success(sampleRadio);
  final holds = <Completer<void>>[];
  final asked = <(CatalogId, String)>[];

  @override
  Future<Result<List<TrackResult>, SearchFailure>> from(
    CatalogId seed, {
    required String languageCode,
  }) async {
    asked.add((seed, languageCode));
    final answer = outcome;
    if (holds.length >= asked.length) await holds[asked.length - 1].future;
    return answer;
  }
}
