import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Target daily water goal in Liters
const double kTargetWaterLiters = 3.0;

/// Tracks the timestamp of the last recorded water intake
final lastWaterIntakeTimeProvider = StateProvider<DateTime?>((ref) => null);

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

class WaterIntakeNotifier extends StateNotifier<double> {
  final Ref _ref;

  WaterIntakeNotifier(this._ref) : super(0.0) {
    _loadTodayIntake();
  }

  static String _keyForDate(DateTime date) {
    return 'water_intake_${date.year}_${date.month}_${date.day}';
  }

  String get _todayKey => _keyForDate(DateTime.now());

  static const String _lastIntakeKey = 'last_water_intake_time';

  Future<void> _loadTodayIntake() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getDouble(_todayKey) ?? 0.0;

    final lastTimeMs = prefs.getInt(_lastIntakeKey);
    if (lastTimeMs != null) {
      _ref.read(lastWaterIntakeTimeProvider.notifier).state =
          DateTime.fromMillisecondsSinceEpoch(lastTimeMs);
    }
  }

  Future<void> addWater(double amountLiters) async {
    final prefs = await SharedPreferences.getInstance();
    final newAmount = (state + amountLiters).clamp(0.0, 10.0);
    state = newAmount;
    await prefs.setDouble(_todayKey, newAmount);

    final now = DateTime.now();
    _ref.read(lastWaterIntakeTimeProvider.notifier).state = now;
    await prefs.setInt(_lastIntakeKey, now.millisecondsSinceEpoch);

    // Refresh weekly analytics stats when water is logged
    _ref.invalidate(waterWeeklyStatsProvider);
  }

  Future<void> addWaterMl(int amountMl) async {
    await addWater(amountMl / 1000.0);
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

  // Baseline defaults for past 6 days if not yet saved in SharedPreferences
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

  // Compute streak of consecutive target-met days ending today or yesterday
  int streak = 0;
  for (int i = daysList.length - 1; i >= 0; i--) {
    if (daysList[i].isTargetMet) {
      streak++;
    } else {
      // If today is not met yet, do not break streak if yesterday was met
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
