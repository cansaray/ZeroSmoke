import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/urge_log.dart';

/// Domain contract for persisting and querying crisis / urge logs.
abstract class CrisisLogRepository {
  Future<List<UrgeLog>> getUrgeLogs({int limit = 30, int offset = 0});
  Future<void> logUrge(UrgeLog log);
}

/// Overridden in the composition root (`main.dart`) with the concrete data implementation.
final Provider<CrisisLogRepository> crisisLogRepositoryProvider = Provider<CrisisLogRepository>((Ref ref) {
  throw UnimplementedError('crisisLogRepositoryProvider must be overridden in ProviderScope');
});
