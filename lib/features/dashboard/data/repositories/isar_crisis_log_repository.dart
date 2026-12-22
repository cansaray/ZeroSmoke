import '../../../../core/database/isar_service.dart';
import '../../domain/models/urge_log.dart';
import '../../domain/repositories/crisis_log_repository.dart';

class IsarCrisisLogRepository implements CrisisLogRepository {
  final IsarService _isarService;

  const IsarCrisisLogRepository(this._isarService);

  @override
  Future<List<UrgeLog>> getUrgeLogs({int limit = 30, int offset = 0}) {
    return _isarService.getUrgeLogs(limit: limit, offset: offset);
  }

  @override
  Future<void> logUrge(UrgeLog log) {
    return _isarService.logUrge(log);
  }
}
