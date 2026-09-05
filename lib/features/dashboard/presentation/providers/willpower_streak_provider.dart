import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mood_history_provider.dart';

/// Data model representing current willpower streak state with 24-Hour Streak Recovery Buffer
class WillpowerStreakData {
  final int streakDays;
  final String statusText;
  final DateTime? lastPositiveDateUtc;
  final bool isStreakSaverActive;
  final DateTime? graceWindowEndUtc;

  const WillpowerStreakData({
    required this.streakDays,
    required this.statusText,
    this.lastPositiveDateUtc,
    this.isStreakSaverActive = false,
    this.graceWindowEndUtc,
  });
}

/// Willpower Streak Engine evaluating consecutive days of positive willpower moods ("Güçlü" / "Kararlı").
/// Features a 24-Hour Streak Recovery Buffer ("Streak Saver") with clean UTC boundary normalization.
class WillpowerStreakNotifier extends StateNotifier<WillpowerStreakData> {
  WillpowerStreakNotifier(this._ref)
      : super(const WillpowerStreakData(streakDays: 0, statusText: '')) {
    _init();
  }

  final Ref _ref;
  static const String _keyPositiveDates = 'willpower_positive_dates_v1';

  /// Normalizes any DateTime to midnight UTC: DateTime.utc(year, month, day)
  static DateTime normalizeToMidnightUtc(DateTime date) {
    final DateTime utc = date.toUtc();
    return DateTime.utc(utc.year, utc.month, utc.day);
  }

  Future<void> _init() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> dateStrings = prefs.getStringList(_keyPositiveDates) ?? <String>[];
    _calculateStreak(dateStrings);
  }

  void _calculateStreak(List<String> dateStrings) {
    if (dateStrings.isEmpty) {
      state = const WillpowerStreakData(streakDays: 0, statusText: '');
      return;
    }

    // Normalize all dates cleanly to midnight UTC
    final Set<DateTime> datesSet = dateStrings
        .map((String s) => normalizeToMidnightUtc(DateTime.parse(s)))
        .toSet();

    final List<DateTime> sortedDates = datesSet.toList()..sort((b, a) => a.compareTo(b));

    if (sortedDates.isEmpty) {
      state = const WillpowerStreakData(streakDays: 0, statusText: '');
      return;
    }

    final DateTime nowUtc = DateTime.now().toUtc();
    final DateTime todayUtc = normalizeToMidnightUtc(nowUtc);
    final DateTime twoDaysAgoUtc = todayUtc.subtract(const Duration(days: 2));

    final DateTime latestUtc = sortedDates.first;

    // Reset streak if last positive mood entry is beyond the 24-hour grace window (missed >= 2 days)
    if (latestUtc.isBefore(twoDaysAgoUtc)) {
      state = const WillpowerStreakData(
        streakDays: 0,
        statusText: '',
      );
      return;
    }

    // Determine if 24-Hour Streak Recovery Buffer ("Streak Saver") is active (missed exactly 1 day: yesterday)
    final bool isStreakSaverActive = latestUtc.isAtSameMomentAs(twoDaysAgoUtc);
    final DateTime graceWindowEndUtc = isStreakSaverActive
        ? todayUtc.add(const Duration(hours: 23, minutes: 59, seconds: 59))
        : todayUtc.add(const Duration(days: 1));

    // Count consecutive positive days backward
    int streak = 0;
    DateTime checkDate = latestUtc;

    for (final DateTime date in sortedDates) {
      if (date.isAtSameMomentAs(checkDate)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (date.isBefore(checkDate)) {
        break;
      }
    }

    String statusText = '';
    if (isStreakSaverActive) {
      statusText = '$streak Gün (Streak Saver Aktif! 🔥🛡️)';
    } else if (streak >= 7) {
      statusText = '$streak Gün Üst Üste Sarsılmaz İrade! 🔥⚡';
    } else if (streak >= 4) {
      statusText = '$streak Gün Üst Üste Güçlü Duruş! 🔥';
    } else if (streak >= 2) {
      statusText = '$streak Gün Üst Üste İrade Serisi! ⚡';
    } else if (streak == 1) {
      statusText = '1 Günlük İrade Başlangıcı! 🌱';
    }

    state = WillpowerStreakData(
      streakDays: streak,
      statusText: statusText,
      lastPositiveDateUtc: latestUtc,
      isStreakSaverActive: isStreakSaverActive,
      graceWindowEndUtc: graceWindowEndUtc,
    );
  }

  Future<void> recordMood(String label, String emoji, int level) async {
    // Synchronize with mood history
    await _ref.read(moodHistoryProvider.notifier).recordMood(
          label: label,
          emoji: emoji,
          level: level,
        );

    final bool isPositive = label == "Güçlü" || label == "Kararlı";
    if (!isPositive) return;

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> dateStrings = prefs.getStringList(_keyPositiveDates) ?? <String>[];

    final DateTime nowNormalizedUtc = normalizeToMidnightUtc(DateTime.now());
    final String todayIsoUtc = nowNormalizedUtc.toIso8601String();

    if (!dateStrings.contains(todayIsoUtc)) {
      dateStrings.add(todayIsoUtc);
      await prefs.setStringList(_keyPositiveDates, dateStrings);
    }

    _calculateStreak(dateStrings);
  }
}

final StateNotifierProvider<WillpowerStreakNotifier, WillpowerStreakData> willpowerStreakProvider =
    StateNotifierProvider<WillpowerStreakNotifier, WillpowerStreakData>((Ref ref) {
  return WillpowerStreakNotifier(ref);
});
