import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WaterIntakeNotifier extends StateNotifier<double> {
  WaterIntakeNotifier() : super(0.0) {
    _loadTodayIntake();
  }

  String get _todayKey {
    final now = DateTime.now();
    return 'water_intake_${now.year}_${now.month}_${now.day}';
  }

  Future<void> _loadTodayIntake() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getDouble(_todayKey) ?? 0.0;
  }

  Future<void> addWater(double amountLiters) async {
    final prefs = await SharedPreferences.getInstance();
    final newAmount = (state + amountLiters).clamp(0.0, 10.0);
    state = newAmount;
    await prefs.setDouble(_todayKey, newAmount);
  }
}

final waterIntakeProvider = StateNotifierProvider<WaterIntakeNotifier, double>((ref) {
  return WaterIntakeNotifier();
});
