import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';

class SunTimes {
  final DateTime sunrise;
  final DateTime sunset;

  const SunTimes({required this.sunrise, required this.sunset});
}

/// Privacy-first solar cycle service.
/// Estimates realistic seasonal sunrise & sunset times purely from the device's
/// local date without requesting GPS / location permissions.
class SunCycleService {
  static const String _keyEnabled = 'sun_cycle_enabled';
  static const String _keySunrise = 'sun_cycle_sunrise';
  static const String _keySunset = 'sun_cycle_sunset';
  static const String _keyLastCalcDate = 'sun_cycle_last_calc_date';

  static Future<bool> isRealTimeSkyEnabled() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyEnabled) ?? false;
  }

  static Future<void> setRealTimeSkyEnabled(bool enabled) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, enabled);
  }

  static String _toDateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  /// Pure seasonal curve estimation for mid-latitude sunrise/sunset (no GPS needed).
  static SunTimes estimateSunTimesForDate(DateTime date) {
    final int dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    // Peaks near June 21 (day 172), troughs near Dec 21 (day 355)
    final double seasonalFactor = math.cos(2 * math.pi * (dayOfYear - 172) / 365.0);

    // Sunrise shifts between ~05:40 (summer) and ~07:45 (winter)
    final int sunriseMinutes = (402 - (seasonalFactor * 62)).round();
    // Sunset shifts between ~20:20 (summer) and ~17:15 (winter)
    final int sunsetMinutes = (1127 + (seasonalFactor * 92)).round();

    return SunTimes(
      sunrise: DateTime(date.year, date.month, date.day, sunriseMinutes ~/ 60, sunriseMinutes % 60),
      sunset: DateTime(date.year, date.month, date.day, sunsetMinutes ~/ 60, sunsetMinutes % 60),
    );
  }

  static Future<SunTimes?> getTodaySunTimes({bool forceRefresh = false}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool isEnabled = prefs.getBool(_keyEnabled) ?? false;

    if (!isEnabled && !forceRefresh) {
      return null;
    }

    final DateTime now = DateTime.now();
    final String todayKey = _toDateKey(now);
    final String? cachedDate = prefs.getString(_keyLastCalcDate);

    if (!forceRefresh && cachedDate == todayKey) {
      final String? sunriseStr = prefs.getString(_keySunrise);
      final String? sunsetStr = prefs.getString(_keySunset);
      if (sunriseStr != null && sunsetStr != null) {
        final DateTime? sr = DateTime.tryParse(sunriseStr);
        final DateTime? ss = DateTime.tryParse(sunsetStr);
        if (sr != null && ss != null) {
          return SunTimes(sunrise: sr, sunset: ss);
        }
      }
    }

    final SunTimes estimated = estimateSunTimesForDate(now);
    await prefs.setString(_keyLastCalcDate, todayKey);
    await prefs.setString(_keySunrise, estimated.sunrise.toIso8601String());
    await prefs.setString(_keySunset, estimated.sunset.toIso8601String());
    return estimated;
  }

  /// Enables real-time sky sync immediately without requiring location permissions.
  static Future<bool> requestLocationPermissionAndSync() async {
    await setRealTimeSkyEnabled(true);
    await getTodaySunTimes(forceRefresh: true);
    return true;
  }
}
