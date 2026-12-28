import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants.dart';

/// Immutable 1-year (2027 → 2028) smoke-free vs. smoking projection.
@immutable
class Projection2028 {
  final double dailyPacks;
  final double packPriceTry;
  final double yearlyMoneyTry;
  final int yearlyCigarettes;
  final int tarGramsAvoided;
  final double lifeRegainedDays;
  final int cleanAirLiters;

  const Projection2028({
    required this.dailyPacks,
    required this.packPriceTry,
    required this.yearlyMoneyTry,
    required this.yearlyCigarettes,
    required this.tarGramsAvoided,
    required this.lifeRegainedDays,
    required this.cleanAirLiters,
  });

  String equivalentReward({required bool isTurkish}) {
    if (yearlyMoneyTry >= 90000) {
      return isTurkish
          ? 'Lüks Avrupa tatili + yeni telefon'
          : 'Luxury European vacation + flagship phone';
    }
    if (yearlyMoneyTry >= 65000) {
      return isTurkish
          ? 'Yurt dışı tatili veya amiral gemisi telefon'
          : 'International vacation or flagship smartphone';
    }
    if (yearlyMoneyTry >= 40000) {
      return isTurkish
          ? '1 haftalık yurt dışı tatili veya yeni telefon'
          : '1-week trip abroad or a brand-new phone';
    }
    return isTurkish
        ? 'Hafta sonu kaçamağı + akıllı saat'
        : 'Weekend getaway + smartwatch';
  }
}

/// Midnight Gold New Year 2027 Theme & 2-Day Window (Dec 31 – Jan 2) Manager.
class NewYear2027Service {
  NewYear2027Service._();

  static const String _keyIntroSeen = 'ny2027_intro_seen_v1';
  static const String _keyPledgeSealed = 'ny2027_pledge_sealed_v1';
  static const String _keyPreferredDailyCigs = 'ny2027_preferred_daily_cigs_v1';
  static const String _keyThemeMode = 'ny2027_theme_mode_v1'; // 'auto' | 'midnight_gold' | 'classic'
  static const String _keyMidnightCelebrated = 'ny2027_midnight_celebrated_v1';

  static String _cachedThemeMode = 'auto';

  /// Current theme override mode: 'auto', 'midnight_gold', or 'classic'.
  static String get themeMode => _cachedThemeMode;

  /// Loads saved theme mode into synchronous memory cache at startup.
  static Future<String> initThemeMode() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _cachedThemeMode = prefs.getString(_keyThemeMode) ?? 'auto';
    return _cachedThemeMode;
  }

  /// Persists user's theme preference ('auto', 'midnight_gold', or 'classic').
  static Future<void> setThemeMode(String mode) async {
    _cachedThemeMode = mode;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemeMode, mode);
  }

  // Midnight Gold Palette
  static const Color midnightBgTop = Color(0xFF070B14);
  static const Color midnightBgBottom = Color(0xFF101726);
  static const Color champagneGold = Color(0xFFF5C563);
  static const Color warmGold = Color(0xFFD99B26);
  static const Color emeraldWin = Color(0xFF10B981);
  static const Color iceWhite = Color(0xFFEAF2FF);
  static const Color smokeCrimson = Color(0xFFEF4444);

  /// Calendar window check: Dec 31, 2026 08:00 through Jan 2, 2027 00:00 (exclusive).
  /// When [now] is omitted and [GiftEditionConfig.forceNewYearPreview] is true,
  /// returns true for preview builds.
  static bool isInCalendarWindow([DateTime? now]) {
    if (now == null && GiftEditionConfig.forceNewYearPreview) return true;
    final DateTime current = now ?? DateTime.now();
    final DateTime start = DateTime(2026, 12, 31, 8, 0);
    final DateTime end = DateTime(2027, 1, 2, 0, 0);
    return !current.isBefore(start) && current.isBefore(end);
  }

  /// Effective check respecting the user's manual Settings toggle:
  /// - 'midnight_gold': always active (user chose to keep New Year theme)
  /// - 'classic': disabled (user chose classic dynamic colors)
  /// - 'auto': active by default during Dec 31 08:00 – Jan 2 00:00 window
  static bool isNewYearWindow([DateTime? now]) {
    if (_cachedThemeMode == 'midnight_gold') return true;
    if (_cachedThemeMode == 'classic') return false;
    return isInCalendarWindow(now);
  }

  /// True strictly during New Year's Day 2027: Jan 1, 2027 00:00 – Jan 2, 2027 00:00.
  /// Used to rotate "Hoşgeldin 2027 ✨" & "Mutlu Yıllar 🎉" in the dashboard top bar.
  static bool isNewYearDay2027([DateTime? now]) {
    final DateTime current = now ?? DateTime.now();
    final DateTime start = DateTime(2027, 1, 1, 0, 0);
    final DateTime end = DateTime(2027, 1, 2, 0, 0);
    return !current.isBefore(start) && current.isBefore(end);
  }

  /// True once 2027 has arrived (Jan 1, 2027 00:00+) for the "2027 Pioneer" badge.
  static bool is2027Started([DateTime? now]) {
    final DateTime current = now ?? DateTime.now();
    return !current.isBefore(DateTime(2027, 1, 1));
  }

  static Future<bool> hasCelebratedMidnight2027() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyMidnightCelebrated) ?? false;
  }

  static Future<void> markMidnight2027Celebrated() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyMidnightCelebrated, true);
  }

  /// Calculates concrete 365-day (2027 → 2028) gains & avoided losses.
  static Projection2028 calculate2028Projection({
    required double dailyPacks,
    double packPriceTry = GiftEditionConfig.defaultPackPriceTry,
  }) {
    final double safePacks = dailyPacks.clamp(0.25, 5.0);
    final double yearlyMoney = safePacks * packPriceTry * 365.0;
    final int yearlyCigs = (safePacks * 20.0 * 365.0).round();
    final int tarGrams = (yearlyCigs * 0.02).round();
    final double lifeDays = (yearlyCigs * 11.0) / 1440.0;
    final int cleanAirLiters = (yearlyCigs * 0.5).round();

    return Projection2028(
      dailyPacks: safePacks,
      packPriceTry: packPriceTry,
      yearlyMoneyTry: yearlyMoney,
      yearlyCigarettes: yearlyCigs,
      tarGramsAvoided: tarGrams,
      lifeRegainedDays: lifeDays,
      cleanAirLiters: cleanAirLiters,
    );
  }

  static Future<bool> hasSeenIntro() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIntroSeen) ?? false;
  }

  static Future<void> markIntroSeen() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIntroSeen, true);
  }

  static Future<bool> hasSealedPledge() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyPledgeSealed) ?? false;
  }

  static Future<void> sealPledge({required double dailyPacks}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPledgeSealed, true);
    await prefs.setInt(_keyPreferredDailyCigs, (dailyPacks * 20).round());
  }

  static Future<int?> getPreferredDailyCigs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyPreferredDailyCigs);
  }
}
