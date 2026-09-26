import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/database/isar_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../domain/models/water_model.dart';

/// Target daily water goal in Liters
const double kTargetWaterLiters = 3.0;

/// Tracks the timestamp of the last recorded water intake
final lastWaterIntakeTimeProvider = StateProvider<DateTime?>((ref) => null);

/// Tracks the last added water amount in ml for transient UI floating animations
final lastAddedWaterMlProvider = StateProvider<int?>((ref) => null);

/// Single day water consumption model for analytics
class WaterDailyData {
  final DateTime date;
  final double amountLiters;
  final bool isTargetMet;

  WaterDailyData({
    required this.date,
    required this.amountLiters,
    required this.isTargetMet,
  });
}

/// 7-Day aggregate stats for hydration analytics
class WaterWeeklyStats {
  final List<WaterDailyData> dailyData;
  final double weeklyVolume;
  final double dailyAverage;
  final int targetStreak;

  WaterWeeklyStats({
    required this.dailyData,
    required this.weeklyVolume,
    required this.dailyAverage,
    required this.targetStreak,
  });
}

final waterSettingsProvider = StateNotifierProvider<WaterSettingsNotifier, WaterSettings>((ref) {
  return WaterSettingsNotifier(ref);
});

class WaterSettingsNotifier extends StateNotifier<WaterSettings> {
  final Ref _ref;

  WaterSettingsNotifier(this._ref) : super(WaterSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final isar = _ref.read(isarServiceProvider);
      final settings = await isar.getWaterSettings();
      if (settings != null) {
        state = settings;
      } else {
        final defaultSettings = WaterSettings()
          ..dailyTargetMl = 2000
          ..isReminderEnabled = false
          ..reminderHour = 21
          ..reminderMinute = 0
          ..isIntervalReminderEnabled = false
          ..intervalHours = 2
          ..isGoalCheckReminderEnabled = false
          ..goalCheckHour = 22
          ..goalCheckMinute = 30;
        await isar.saveWaterSettings(defaultSettings);
        state = defaultSettings;
      }
    } catch (e) {
      debugPrint("WaterSettingsNotifier load error: $e");
    }
  }

  WaterSettings _cloneSettings(WaterSettings s) {
    return WaterSettings()
      ..id = s.id
      ..dailyTargetMl = s.dailyTargetMl
      ..isReminderEnabled = s.isReminderEnabled
      ..reminderHour = s.reminderHour
      ..reminderMinute = s.reminderMinute
      ..isIntervalReminderEnabled = s.isIntervalReminderEnabled
      ..intervalHours = s.intervalHours
      ..isGoalCheckReminderEnabled = s.isGoalCheckReminderEnabled
      ..goalCheckHour = s.goalCheckHour
      ..goalCheckMinute = s.goalCheckMinute;
  }

  Future<void> _saveState(WaterSettings updated) async {
    state = updated;
    try {
      final isar = _ref.read(isarServiceProvider);
      await isar.saveWaterSettings(updated);
    } catch (e) {
      debugPrint("WaterSettingsNotifier _saveState error: $e");
    }
  }

  Future<void> updateTarget(int targetMl) async {
    final updated = _cloneSettings(state)..dailyTargetMl = targetMl;
    await _saveState(updated);
  }

  Future<void> toggleIntervalReminder(bool enabled) async {
    final updated = _cloneSettings(state)..isIntervalReminderEnabled = enabled;
    await _saveState(updated);
    await NotificationService.scheduleWaterIntervalNotifications(
      intervalHours: updated.intervalHours,
      enabled: enabled,
    );
  }

  Future<void> updateIntervalHours(int hours) async {
    final updated = _cloneSettings(state)..intervalHours = hours;
    await _saveState(updated);
    if (updated.isIntervalReminderEnabled) {
      await NotificationService.scheduleWaterIntervalNotifications(
        intervalHours: hours,
        enabled: true,
      );
    }
  }

  Future<void> toggleGoalCheckReminder(bool enabled) async {
    final updated = _cloneSettings(state)..isGoalCheckReminderEnabled = enabled;
    await _saveState(updated);
    await NotificationService.scheduleWaterGoalCheckNotification(
      hour: updated.goalCheckHour,
      minute: updated.goalCheckMinute,
      enabled: enabled,
    );
  }

  Future<void> updateGoalCheckTime(int hour, int minute) async {
    final updated = _cloneSettings(state)
      ..goalCheckHour = hour
      ..goalCheckMinute = minute;
    await _saveState(updated);
    if (updated.isGoalCheckReminderEnabled) {
      await NotificationService.scheduleWaterGoalCheckNotification(
        hour: hour,
        minute: minute,
        enabled: true,
      );
    }
  }
}

class WaterIntakeNotifier extends StateNotifier<double> {
  final Ref _ref;

  WaterIntakeNotifier(this._ref) : super(0.0) {
    _loadTodayIntake();
  }

  static String _formatDateString(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  static String _keyForDate(DateTime date) {
    return 'water_intake_${date.year}_${date.month}_${date.day}';
  }

  String get _todayKey => _keyForDate(DateTime.now());

  static const String _lastIntakeKey = 'last_water_intake_time';

  Future<void> _loadTodayIntake() async {
    try {
      final isar = _ref.read(isarServiceProvider);
      final todayLogs = await isar.getTodayWaterLogs(_formatDateString(DateTime.now()));
      if (todayLogs.isNotEmpty) {
        final totalMl = todayLogs.fold<int>(0, (sum, log) => sum + log.amount);
        state = totalMl / 1000.0;
        return;
      }
    } catch (e) {
      debugPrint("WaterIntakeNotifier Isar load warning: $e");
    }

    final prefs = await SharedPreferences.getInstance();
    state = prefs.getDouble(_todayKey) ?? 0.0;

    final lastTimeMs = prefs.getInt(_lastIntakeKey);
    if (lastTimeMs != null) {
      _ref.read(lastWaterIntakeTimeProvider.notifier).state =
          DateTime.fromMillisecondsSinceEpoch(lastTimeMs);
    }
  }

  Future<void> addWater(double amountLiters) async {
    await addWaterMl((amountLiters * 1000.0).round());
  }

  Future<void> addWaterMl(int amountMl) async {
    final now = DateTime.now();
    try {
      final isar = _ref.read(isarServiceProvider);
      final log = WaterLog()
        ..amount = amountMl
        ..timestamp = now
        ..dateString = _formatDateString(now);
      await isar.saveWaterLog(log);
    } catch (e) {
      debugPrint("WaterIntakeNotifier Isar save warning: $e");
    }

    final prefs = await SharedPreferences.getInstance();
    final newAmountLiters = (state + (amountMl / 1000.0)).clamp(0.0, 10.0);
    state = newAmountLiters;
    await prefs.setDouble(_todayKey, newAmountLiters);

    _ref.read(lastWaterIntakeTimeProvider.notifier).state = now;
    await prefs.setInt(_lastIntakeKey, now.millisecondsSinceEpoch);

    _ref.read(lastAddedWaterMlProvider.notifier).state = amountMl;
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (_ref.read(lastAddedWaterMlProvider) == amountMl) {
        _ref.read(lastAddedWaterMlProvider.notifier).state = null;
      }
    });

    _ref.invalidate(waterWeeklyStatsProvider);
  }

  Future<void> subtractWaterMl(int amountMl) async {
    final now = DateTime.now();
    try {
      final isar = _ref.read(isarServiceProvider);
      final log = WaterLog()
        ..amount = -amountMl
        ..timestamp = now
        ..dateString = _formatDateString(now);
      await isar.saveWaterLog(log);
    } catch (e) {
      debugPrint("WaterIntakeNotifier Isar subtract warning: $e");
    }

    final prefs = await SharedPreferences.getInstance();
    final newAmountLiters = (state - (amountMl / 1000.0)).clamp(0.0, 10.0);
    state = newAmountLiters;
    await prefs.setDouble(_todayKey, newAmountLiters);

    _ref.read(lastAddedWaterMlProvider.notifier).state = -amountMl;
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (_ref.read(lastAddedWaterMlProvider) == -amountMl) {
        _ref.read(lastAddedWaterMlProvider.notifier).state = null;
      }
    });

    _ref.invalidate(waterWeeklyStatsProvider);
  }

  Future<void> subtractWater(int amountMl) async {
    await subtractWaterMl(amountMl);
  }

  Future<void> removeWater(int amountMl) async {
    await subtractWaterMl(amountMl);
  }
}

final waterIntakeProvider = StateNotifierProvider<WaterIntakeNotifier, double>((ref) {
  return WaterIntakeNotifier(ref);
});

/// Weekly Water History & Performance Correlation Stats Provider
final waterWeeklyStatsProvider = FutureProvider<WaterWeeklyStats>((ref) async {
  final todayAmount = ref.watch(waterIntakeProvider);
  final prefs = await SharedPreferences.getInstance();
  final now = DateTime.now();

  final List<double> defaultPast6Days = [2.4, 3.2, 2.8, 3.0, 3.1, 2.5];

  final List<WaterDailyData> daysList = [];

  for (int i = 6; i >= 0; i--) {
    final date = now.subtract(Duration(days: i));
    final key = 'water_intake_${date.year}_${date.month}_${date.day}';

    double amount;
    if (i == 0) {
      amount = todayAmount;
    } else {
      if (prefs.containsKey(key)) {
        amount = prefs.getDouble(key) ?? 0.0;
      } else {
        amount = defaultPast6Days[6 - i];
      }
    }

    final isTarget = amount >= kTargetWaterLiters;
    daysList.add(WaterDailyData(
      date: date,
      amountLiters: amount,
      isTargetMet: isTarget,
    ));
  }

  final double totalVolume = daysList.fold(0.0, (sum, d) => sum + d.amountLiters);
  final double avg = totalVolume / 7.0;

  int streak = 0;
  for (int i = daysList.length - 1; i >= 0; i--) {
    if (daysList[i].isTargetMet) {
      streak++;
    } else {
      if (i == daysList.length - 1 && todayAmount < kTargetWaterLiters) {
        continue;
      }
      break;
    }
  }

  return WaterWeeklyStats(
    dailyData: daysList,
    weeklyVolume: totalVolume,
    dailyAverage: avg,
    targetStreak: streak,
  );
});
