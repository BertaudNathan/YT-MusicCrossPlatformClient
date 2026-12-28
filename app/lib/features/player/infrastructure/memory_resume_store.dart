import 'package:ytmusic_client/features/player/domain/resume_point.dart';

/// Le temps de la session, sans espace local (web) : rien à reprendre au
/// relancement.
final class MemoryResumeStore implements ResumeStore {
  ResumePoint? _point;

  @override
  Future<ResumePoint?> load() async => _point;

  @override
  Future<void> save(ResumePoint point) async => _point = point;
}
