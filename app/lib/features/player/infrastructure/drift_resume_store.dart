import 'dart:convert';

import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/player/domain/resume_point.dart';
import 'package:ytmusic_client/features/player/infrastructure/resume_point_json.dart';

/// Dans les réglages de l'espace du compte, base chiffrée (ADR 0006) :
/// supprimé avec l'espace.
final class DriftResumeStore implements ResumeStore {
  const new(this._db);

  /// Nom du réglage qui garde le point de reprise, en JSON.
  static const settingName = 'player_resume_point';

  final SpaceDatabase _db;

  @override
  Future<ResumePoint?> load() async {
    final raw = await _db.setting(settingName);
    if (raw == null) return null;
    try {
      return resumePointFromJson(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> save(ResumePoint point) =>
      _db.saveSetting(settingName, jsonEncode(resumePointToJson(point)));
}
