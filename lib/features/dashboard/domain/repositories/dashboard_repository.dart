import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dream_chest_goal.dart';
import '../models/user_stats.dart';

/// Domain contract for dashboard persistence, decoupling presentation notifiers
/// from the underlying local database engine (Isar).
abstract class DashboardRepository {
  Future<UserStats?> getUserStats();
  Future<void> saveUserStats(UserStats stats);

  Future<List<DreamChestGoal>> getSavingsGoals();
  Future<void> addSavingsGoal(DreamChestGoal goal);
  Future<void> upsertSavingsGoalPrice({
    required String title,
    required double newAmount,
    String? iconPath,
    int? id,
  });
  Future<void> deleteSavingsGoal(int id);

  Future<void> resetAllDashboardData();
}

/// Overridden in the composition root (`main.dart`) with the concrete data implementation.
final Provider<DashboardRepository> dashboardRepositoryProvider = Provider<DashboardRepository>((Ref ref) {
  throw UnimplementedError('dashboardRepositoryProvider must be overridden in ProviderScope');
});
