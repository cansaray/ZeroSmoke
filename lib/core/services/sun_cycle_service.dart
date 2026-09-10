import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_calculator/solar_calculator.dart';

class SunTimes {
  final DateTime sunrise;
  final DateTime sunset;

  const SunTimes({required this.sunrise, required this.sunset});
}

class SunCycleService {
  static const String _keyEnabled = 'sun_cycle_enabled';
  static const String _keySunrise = 'sun_cycle_sunrise';
  static const String _keySunset = 'sun_cycle_sunset';
  static const String _keyLastCalcDate = 'sun_cycle_last_calc_date';
  static const String _keyLat = 'sun_cycle_latitude';
  static const String _keyLng = 'sun_cycle_longitude';

  /// True if user enabled real-time sky feature
  static Future<bool> isRealTimeSkyEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyEnabled) ?? false;
  }

  /// Enable or disable real-time sky feature
  static Future<void> setRealTimeSkyEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, enabled);
  }

  /// Format date as YYYY-MM-DD for cache invalidation
  static String _toDateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  /// Returns today's calculated sunrise & sunset times if available.
  /// Handles cache validation (once a day) and fallbacks.
  static Future<SunTimes?> getTodaySunTimes({bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final bool isEnabled = prefs.getBool(_keyEnabled) ?? false;

    if (!isEnabled && !forceRefresh) {
      return null;
    }

    final todayKey = _toDateKey(DateTime.now());
    final cachedDate = prefs.getString(_keyLastCalcDate);

    // 1. Check if cache is valid for today
    if (!forceRefresh && cachedDate == todayKey) {
      final sunriseStr = prefs.getString(_keySunrise);
      final sunsetStr = prefs.getString(_keySunset);

      if (sunriseStr != null && sunsetStr != null) {
        try {
          final sunrise = DateTime.parse(sunriseStr);
          final sunset = DateTime.parse(sunsetStr);
          return SunTimes(sunrise: sunrise, sunset: sunset);
        } catch (e) {
          debugPrint('SunCycleService: Error parsing cached sun times: $e');
        }
      }
    }

    // 2. Fetch position & calculate new times for today
    try {
      final position = await _getCurrentCoordinates();
      if (position == null) {
        // Fallback to stored lat/lng if position failed
        final savedLat = prefs.getDouble(_keyLat);
        final savedLng = prefs.getDouble(_keyLng);
        if (savedLat != null && savedLng != null) {
          return await _calculateAndSaveSunTimes(savedLat, savedLng, todayKey, prefs);
        }
        return null;
      }

      return await _calculateAndSaveSunTimes(
        position.latitude,
        position.longitude,
        todayKey,
        prefs,
      );
    } catch (e) {
      debugPrint('SunCycleService: Failed to get location or calculate sun times: $e');
      return null;
    }
  }

  /// Calculates sunrise and sunset for given coordinates and caches them in SharedPreferences.
  static Future<SunTimes> _calculateAndSaveSunTimes(
    double latitude,
    double longitude,
    String todayKey,
    SharedPreferences prefs,
  ) async {
    final now = DateTime.now();
    final instant = Instant(
      year: now.year,
      month: now.month,
      day: now.day,
      timeZoneOffset: now.timeZoneOffset.inHours.toDouble(),
    );

    final calculator = SolarCalculator(instant, latitude, longitude);

    final Instant srInstant = calculator.sunriseTime;
    final Instant ssInstant = calculator.sunsetTime;

    final DateTime sunrise = DateTime(
      srInstant.year,
      srInstant.month,
      srInstant.day,
      srInstant.hour,
      srInstant.minute,
    );
    final DateTime sunset = DateTime(
      ssInstant.year,
      ssInstant.month,
      ssInstant.day,
      ssInstant.hour,
      ssInstant.minute,
    );

    // Save to SharedPreferences
    await prefs.setString(_keyLastCalcDate, todayKey);
    await prefs.setDouble(_keyLat, latitude);
    await prefs.setDouble(_keyLng, longitude);
    await prefs.setString(_keySunrise, sunrise.toIso8601String());
    await prefs.setString(_keySunset, sunset.toIso8601String());

    return SunTimes(sunrise: sunrise, sunset: sunset);
  }

  /// Requests location permissions and returns current position if granted.
  static Future<Position?> _getCurrentCoordinates() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('SunCycleService: Location services are disabled.');
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('SunCycleService: Location permissions are denied.');
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('SunCycleService: Location permissions are permanently denied.');
      return null;
    }

    try {
      // Try to get last known position first for instant result
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        return lastKnown;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (e) {
      debugPrint('SunCycleService: Error retrieving position: $e');
      return null;
    }
  }

  /// Helper to prompt location permission directly from Settings toggle
  static Future<bool> requestLocationPermissionAndSync() async {
    final position = await _getCurrentCoordinates();
    if (position != null) {
      await setRealTimeSkyEnabled(true);
      await getTodaySunTimes(forceRefresh: true);
      return true;
    }
    return false;
  }
}
