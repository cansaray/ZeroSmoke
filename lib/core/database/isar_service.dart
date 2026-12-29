import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/dashboard/domain/models/user_stats.dart';
import '../../features/dashboard/domain/models/urge_log.dart';
import '../../features/dashboard/domain/models/relapse_log.dart';
import '../../features/dashboard/domain/models/dream_chest_goal.dart';
import '../settings/domain/models/settings_model.dart';
import '../auth/domain/models/user_model.dart';

final Provider<IsarService> isarServiceProvider = Provider<IsarService>((ProviderRef<IsarService> ref) {
  return IsarService();
});

class IsarService {
  static const String _webUserStatsKey = 'nefes_web_user_stats_v1';
  static const String _webUserModelKey = 'nefes_web_user_model_v1';
  static const String _webSettingsKey = 'nefes_web_settings_v1';
  static const String _webUrgeLogsKey = 'nefes_web_urge_logs_v1';
  static const String _webRelapseLogsKey = 'nefes_web_relapse_logs_v1';
  static const String _webGoalsKey = 'nefes_web_dream_chest_goals_v1';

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
    if (kIsWeb) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_webUserStatsKey, jsonEncode(stats.toMap()));
      return;
    }
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.userStats.put(stats);
    });
  }

  Future<UserStats?> getUserStats() async {
    if (kIsWeb) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_webUserStatsKey);
      if (raw == null || raw.isEmpty) return null;
      try {
        final Map<String, dynamic> map = jsonDecode(raw) as Map<String, dynamic>;
        return UserStats.fromMap(map)..id = 1;
      } catch (_) {
        return null;
      }
    }
    final Isar isar = await db;
    return await isar.userStats.where().findFirst();
  }

  // User Model (For Sync/Auth)
  Future<void> saveUser(UserModel user) async {
    if (kIsWeb) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_webUserModelKey, jsonEncode(user.toMap()));
      return;
    }
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.userModels.put(user);
    });
  }

  Future<UserModel?> getUser() async {
    if (kIsWeb) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_webUserModelKey);
      if (raw == null || raw.isEmpty) return null;
      try {
        return UserModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    }
    final Isar isar = await db;
    return await isar.userModels.where().findFirst();
  }

  // Settings
  Future<void> saveSettings(SettingsModel settings) async {
    if (kIsWeb) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_webSettingsKey, jsonEncode(settings.toMap()));
      return;
    }
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.settingsModels.put(settings);
    });
  }

  Future<SettingsModel?> getSettings() async {
    if (kIsWeb) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_webSettingsKey);
      if (raw == null || raw.isEmpty) return null;
      try {
        return SettingsModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    }
    final Isar isar = await db;
    return await isar.settingsModels.where().findFirst();
  }

  // Urge Logs with Keyed Pagination & Offset
  Future<void> logUrge(UrgeLog log) async {
    if (kIsWeb) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<String> rawList = prefs.getStringList(_webUrgeLogsKey) ?? <String>[];
      final Map<String, dynamic> map = <String, dynamic>{
        'id': DateTime.now().millisecondsSinceEpoch,
        'timestamp': log.timestamp.toIso8601String(),
        'intensity': log.intensity,
        'trigger': log.trigger,
        'notes': log.notes,
        'sentiment': log.sentiment,
        'weather': log.weather,
        'location': log.location,
        'sleepQuality': log.sleepQuality,
        'hrv': log.hrv,
        'heartRate': log.heartRate,
        'riskScore': log.riskScore,
      };
      rawList.add(jsonEncode(map));
      await prefs.setStringList(_webUrgeLogsKey, rawList);
      return;
    }
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.urgeLogs.put(log);
    });
  }

  Future<List<UrgeLog>> getUrgeLogs({int limit = 30, int offset = 0}) async {
    if (kIsWeb) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<String> rawList = prefs.getStringList(_webUrgeLogsKey) ?? <String>[];
      final List<UrgeLog> logs = <UrgeLog>[];
      for (final String item in rawList) {
        try {
          final Map<String, dynamic> m = jsonDecode(item) as Map<String, dynamic>;
          logs.add(
            UrgeLog()
              ..id = (m['id'] as int?) ?? 0
              ..timestamp = DateTime.tryParse(m['timestamp'] as String? ?? '') ?? DateTime.now()
              ..intensity = (m['intensity'] as int?) ?? 0
              ..trigger = m['trigger'] as String?
              ..notes = m['notes'] as String?
              ..sentiment = m['sentiment'] as String?
              ..weather = m['weather'] as String?
              ..location = m['location'] as String?
              ..sleepQuality = m['sleepQuality'] as String?
              ..hrv = (m['hrv'] as num?)?.toDouble()
              ..heartRate = m['heartRate'] as int?
              ..riskScore = (m['riskScore'] as num?)?.toDouble(),
          );
        } catch (_) {}
      }
      logs.sort((UrgeLog a, UrgeLog b) => b.timestamp.compareTo(a.timestamp));
      if (offset >= logs.length) return <UrgeLog>[];
      final int end = (offset + limit).clamp(offset, logs.length);
      return logs.sublist(offset, end);
    }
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
    if (kIsWeb) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<String> rawList = prefs.getStringList(_webRelapseLogsKey) ?? <String>[];
      rawList.add(jsonEncode(<String, dynamic>{
        'id': DateTime.now().millisecondsSinceEpoch,
        'timestamp': log.timestamp.toIso8601String(),
        'trigger': log.trigger,
        'feelings': log.feelings,
        'notes': log.notes,
      }));
      await prefs.setStringList(_webRelapseLogsKey, rawList);
      return;
    }
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.relapseLogs.put(log);
    });
  }

  /// Clears all collections in Isar (or Web local storage).
  Future<void> clearAllData() async {
    if (kIsWeb) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_webUserStatsKey);
      await prefs.remove(_webUserModelKey);
      await prefs.remove(_webSettingsKey);
      await prefs.remove(_webUrgeLogsKey);
      await prefs.remove(_webRelapseLogsKey);
      await prefs.remove(_webGoalsKey);
      return;
    }
    final Isar isar = await db;
    await isar.writeTxn(() async {
      await isar.clear();
    });
  }
}
