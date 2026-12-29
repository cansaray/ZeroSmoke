import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/database/isar_service.dart';
import '../../domain/models/dream_chest_goal.dart';
import '../../domain/models/relapse_log.dart';
import '../../domain/models/urge_log.dart';
import '../../domain/models/user_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';

class IsarDashboardRepository implements DashboardRepository {
  static const String _webGoalsKey = 'nefes_web_dream_chest_goals_v1';

  final IsarService _isarService;

  const IsarDashboardRepository(this._isarService);

  @override
  Future<UserStats?> getUserStats() => _isarService.getUserStats();

  @override
  Future<void> saveUserStats(UserStats stats) => _isarService.saveUserStats(stats);

  Future<List<DreamChestGoal>> _loadWebGoals() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> rawList = prefs.getStringList(_webGoalsKey) ?? <String>[];
    final List<DreamChestGoal> goals = <DreamChestGoal>[];
    for (final String item in rawList) {
      try {
        final Map<String, dynamic> m = jsonDecode(item) as Map<String, dynamic>;
        final DreamChestGoal g = DreamChestGoal(
          title: m['title'] as String?,
          targetAmount: (m['targetAmount'] as num?)?.toDouble() ?? 0.0,
          iconPath: m['iconPath'] as String?,
          createdAt: m['createdAt'] != null ? DateTime.tryParse(m['createdAt'] as String) : null,
        )..id = (m['id'] as int?) ?? 1;
        goals.add(g);
      } catch (_) {}
    }
    return goals;
  }

  Future<void> _saveWebGoals(List<DreamChestGoal> goals) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> encoded = goals
        .map((DreamChestGoal g) => jsonEncode(<String, dynamic>{
              'id': g.id,
              'title': g.title,
              'targetAmount': g.targetAmount,
              'iconPath': g.iconPath,
              'createdAt': g.createdAt?.toIso8601String(),
            }))
        .toList();
    await prefs.setStringList(_webGoalsKey, encoded);
  }

  @override
  Future<List<DreamChestGoal>> getSavingsGoals() async {
    if (kIsWeb) return _loadWebGoals();
    final Isar db = await _isarService.db;
    return db.dreamChestGoals.where().findAll();
  }

  @override
  Future<void> addSavingsGoal(DreamChestGoal goal) async {
    if (kIsWeb) {
      final List<DreamChestGoal> goals = await _loadWebGoals();
      if (goal.id == Isar.autoIncrement || goal.id <= 0) {
        final int maxId = goals.fold<int>(0, (int prev, DreamChestGoal g) => g.id > prev ? g.id : prev);
        goal.id = maxId + 1;
      }
      goals.removeWhere((DreamChestGoal g) => g.id == goal.id);
      goals.add(goal);
      await _saveWebGoals(goals);
      return;
    }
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
    if (kIsWeb) {
      final List<DreamChestGoal> goals = await _loadWebGoals();
      if (id != null && id > 0) {
        final int idx = goals.indexWhere((DreamChestGoal g) => g.id == id);
        if (idx >= 0) {
          goals[idx].targetAmount = newAmount;
        } else {
          goals.add(DreamChestGoal(
            title: title,
            targetAmount: newAmount,
            iconPath: iconPath ?? '🎁',
            createdAt: DateTime.now(),
          )..id = id);
        }
        await _saveWebGoals(goals);
        return;
      }
      final int idx = goals.indexWhere((DreamChestGoal g) => g.title == title);
      if (idx >= 0) {
        goals[idx].targetAmount = newAmount;
      } else {
        final int maxId = goals.fold<int>(0, (int prev, DreamChestGoal g) => g.id > prev ? g.id : prev);
        goals.add(DreamChestGoal(
          title: title,
          targetAmount: newAmount,
          iconPath: iconPath ?? '🎁',
          createdAt: DateTime.now(),
        )..id = maxId + 1);
      }
      await _saveWebGoals(goals);
      return;
    }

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
    if (kIsWeb) {
      final List<DreamChestGoal> goals = await _loadWebGoals();
      goals.removeWhere((DreamChestGoal g) => g.id == id);
      await _saveWebGoals(goals);
      return;
    }
    final Isar db = await _isarService.db;
    await db.writeTxn(() => db.dreamChestGoals.delete(id));
  }

  @override
  Future<void> resetAllDashboardData() async {
    if (kIsWeb) {
      await _isarService.clearAllData();
      return;
    }
    final Isar db = await _isarService.db;
    await db.writeTxn(() async {
      await db.dreamChestGoals.clear();
      await db.userStats.clear();
      await db.urgeLogs.clear();
      await db.relapseLogs.clear();
    });
  }
}
