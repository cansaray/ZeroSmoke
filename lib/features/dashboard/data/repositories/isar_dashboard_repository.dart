import 'package:isar_community/isar.dart';

import '../../../../core/database/isar_service.dart';
import '../../domain/models/dream_chest_goal.dart';
import '../../domain/models/relapse_log.dart';
import '../../domain/models/urge_log.dart';
import '../../domain/models/user_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';

class IsarDashboardRepository implements DashboardRepository {
  final IsarService _isarService;

  const IsarDashboardRepository(this._isarService);

  @override
  Future<UserStats?> getUserStats() => _isarService.getUserStats();

  @override
  Future<void> saveUserStats(UserStats stats) => _isarService.saveUserStats(stats);

  @override
  Future<List<DreamChestGoal>> getSavingsGoals() async {
    final Isar db = await _isarService.db;
    return db.dreamChestGoals.where().findAll();
  }

  @override
  Future<void> addSavingsGoal(DreamChestGoal goal) async {
    final Isar db = await _isarService.db;
    await db.writeTxn(() => db.dreamChestGoals.put(goal));
  }

  @override
  Future<void> upsertSavingsGoalPrice({
    required String title,
    required double newAmount,
    String? iconPath,
    int? id,
  }) async {
    final Isar db = await _isarService.db;

    if (id != null && id > 0) {
      final DreamChestGoal? existing = await db.dreamChestGoals.get(id);
      if (existing != null) {
        existing.targetAmount = newAmount;
        await db.writeTxn(() => db.dreamChestGoals.put(existing));
      } else {
        final DreamChestGoal newGoal = DreamChestGoal(
          title: title,
          targetAmount: newAmount,
          iconPath: iconPath ?? '🎁',
          createdAt: DateTime.now(),
        )..id = id;
        await db.writeTxn(() => db.dreamChestGoals.put(newGoal));
      }
      return;
    }

    final List<DreamChestGoal> goals = await db.dreamChestGoals.where().findAll();
    final DreamChestGoal? match = goals.where((DreamChestGoal g) => g.title == title).firstOrNull;
    if (match != null) {
      match.targetAmount = newAmount;
      await db.writeTxn(() => db.dreamChestGoals.put(match));
    } else {
      final DreamChestGoal newGoal = DreamChestGoal(
        title: title,
        targetAmount: newAmount,
        iconPath: iconPath ?? '🎁',
        createdAt: DateTime.now(),
      );
      await db.writeTxn(() => db.dreamChestGoals.put(newGoal));
    }
  }

  @override
  Future<void> deleteSavingsGoal(int id) async {
    final Isar db = await _isarService.db;
    await db.writeTxn(() => db.dreamChestGoals.delete(id));
  }

  @override
  Future<void> resetAllDashboardData() async {
    final Isar db = await _isarService.db;
    await db.writeTxn(() async {
      await db.dreamChestGoals.clear();
      await db.userStats.clear();
      await db.urgeLogs.clear();
      await db.relapseLogs.clear();
    });
  }
}
