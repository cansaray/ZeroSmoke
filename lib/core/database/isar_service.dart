import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/dashboard/domain/models/user_stats.dart';
import '../../features/dashboard/domain/models/urge_log.dart';
import '../../features/dashboard/domain/models/relapse_log.dart';
import '../../features/dashboard/domain/models/dream_chest_goal.dart';
import '../../features/dashboard/domain/models/water_model.dart';
import '../settings/domain/models/settings_model.dart';
import '../auth/domain/models/user_model.dart';

final Provider<IsarService> isarServiceProvider = Provider<IsarService>((ProviderRef<IsarService> ref) {
  return IsarService();
});

class IsarService {
  Isar? _isar;
  Future<Isar>? _openFuture;

  Future<Isar> get db async {
    if (_isar != null) return _isar!;
    
    if (_openFuture != null) return _openFuture!;
    
    _openFuture = openDB();
    _isar = await _openFuture;
    return _isar!;
  }

  Future<Isar> openDB() async {
    try {
      debugPrint("Isar: Starting database open process...");
      final Directory dir = await getApplicationDocumentsDirectory();
      debugPrint("Isar: Storage directory: ${dir.path}");
      
      final Isar? existingInstance = Isar.getInstance();
      if (existingInstance != null) {
        debugPrint("Isar: Found existing instance.");
        return existingInstance;
      }

      debugPrint("Isar: Opening new instance...");
      final Isar isar = await Isar.open(
        <CollectionSchema<dynamic>>[
          UserStatsSchema,
          UrgeLogSchema,
          RelapseLogSchema,
          SettingsModelSchema,
          UserModelSchema,
          DreamChestGoalSchema,
          WaterLogSchema,
          WaterSettingsSchema,
        ],
        directory: dir.path,
        inspector: false,
      );
      debugPrint("Isar: Database opened successfully.");
      return isar;
    } catch (e, stack) {
      debugPrint("Isar: CRITICAL ERROR opening database: $e");
      debugPrint(stack.toString());
      _openFuture = null; // Allow retry
      rethrow;
    }
  }

  // User Stats (For Dashboard)
  Future<void> saveUserStats(UserStats stats) async {
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.userStats.put(stats);
    });
  }

  Future<UserStats?> getUserStats() async {
    final Isar isar = await db;
    return await isar.userStats.where().findFirst();
  }

  // User Model (For Sync/Auth)
  Future<void> saveUser(UserModel user) async {
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.userModels.put(user);
    });
  }

  Future<UserModel?> getUser() async {
    final Isar isar = await db;
    return await isar.userModels.where().findFirst();
  }

  // Settings
  Future<void> saveSettings(SettingsModel settings) async {
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.settingsModels.put(settings);
    });
  }

  Future<SettingsModel?> getSettings() async {
    final Isar isar = await db;
    return await isar.settingsModels.where().findFirst();
  }

  // Urge Logs with Keyed Pagination & Offset
  Future<void> logUrge(UrgeLog log) async {
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.urgeLogs.put(log);
    });
  }

  Future<List<UrgeLog>> getUrgeLogs({int limit = 30, int offset = 0}) async {
    final Isar isar = await db;
    return await isar.urgeLogs
        .where()
        .sortByTimestampDesc()
        .offset(offset)
        .limit(limit)
        .findAll();
  }

  // Relapse Logs
  Future<void> logRelapse(RelapseLog log) async {
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.relapseLogs.put(log);
    });
  }

  // Water Logs
  Future<void> saveWaterLog(WaterLog log) async {
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.waterLogs.put(log);
    });
  }

  Future<List<WaterLog>> getTodayWaterLogs(String dateString) async {
    final Isar isar = await db;
    return await isar.waterLogs.where().dateStringEqualTo(dateString).findAll();
  }

  // Water Settings
  Future<void> saveWaterSettings(WaterSettings settings) async {
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.waterSettings.put(settings);
    });
  }

  Future<WaterSettings?> getWaterSettings() async {
    final Isar isar = await db;
    return await isar.waterSettings.where().findFirst();
  }
}
