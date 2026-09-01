import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final streakProvider = StateNotifierProvider<StreakNotifier, int>((ref) {
  return StreakNotifier();
});

class StreakNotifier extends StateNotifier<int> {
  StreakNotifier() : super(0) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final lastRead = prefs.getString('last_quote_read_date');
    final currentStreak = prefs.getInt('quote_streak') ?? 0;
    
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month}-${now.day}";
    
    if (lastRead == todayStr) {
      state = currentStreak;
      return;
    }

    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayStr = "${yesterday.year}-${yesterday.month}-${yesterday.day}";

    if (lastRead == yesterdayStr) {
      final newStreak = currentStreak + 1;
      await prefs.setInt('quote_streak', newStreak);
      await prefs.setString('last_quote_read_date', todayStr);
      state = newStreak;
    } else {
      await prefs.setInt('quote_streak', 1);
      await prefs.setString('last_quote_read_date', todayStr);
      state = 1;
    }
  }
}
