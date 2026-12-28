import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';

class CurrencyRates {
  final Map<String, double> rates;
  final DateTime lastFetched;

  const CurrencyRates({
    required this.rates,
    required this.lastFetched,
  });

  double get tryRate => rates['TRY'] ?? 1.0;
  double get usdRate => rates['USD'] ?? 0.029;
  double get eurRate => rates['EUR'] ?? 0.027;
  double get gbpRate => rates['GBP'] ?? 0.023;

  static final CurrencyRates defaults = CurrencyRates(
    rates: const <String, double>{
      'TRY': 1.0,
      'USD': 0.029,
      'EUR': 0.027,
      'GBP': 0.023,
      'JPY': 4.42,
      'CHF': 0.026,
      'CAD': 0.040,
      'AUD': 0.044,
      'SAR': 0.108,
      'AED': 0.106,
      'GOLD': 0.00033,
      'BTC': 0.00000045,
    },
    lastFetched: DateTime.fromMillisecondsSinceEpoch(0),
  );
}

class CurrencyRateService {
  static const String _ratesKey = 'cached_currency_rates_json_v2';
  static const String _timeKey = 'cached_currency_rates_time_v2';
  static const Duration _ttl = Duration(hours: 12);
  static CurrencyRates _cachedRates = CurrencyRates.defaults;

  static double convertFromTry(double tryAmount, String currencyCode) {
    final String code = currencyCode.toUpperCase();
    if (code == 'TRY') return tryAmount;
    final double? rate = _cachedRates.rates[code];
    if (rate != null && rate > 0) {
      return tryAmount * rate;
    }
    final double? defaultRate = CurrencyRates.defaults.rates[code];
    return tryAmount * (defaultRate ?? 1.0);
  }

  /// Checks FX rate shift delta (>= 2%) and triggers proactive push notification
  static Future<void> checkAndDispatchFxShiftNotification(CurrencyRates oldRates, CurrencyRates newRates) async {
    if (oldRates.usdRate <= 0) return;

    final double usdDelta = (newRates.usdRate - oldRates.usdRate) / oldRates.usdRate;
    final double eurDelta = (newRates.eurRate - oldRates.eurRate) / oldRates.eurRate;

    if (usdDelta >= 0.02 || eurDelta >= 0.02) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final bool isTr = (prefs.getString('app_locale') ?? 'tr') == 'tr';
      await NotificationService.showNotification(
        id: 8888,
        title: isTr ? 'Tasarrufunuz Değer Kazandı! 📈' : 'Your Savings Grew in Value! 📈',
        body: isTr
            ? 'Döviz kurlarındaki hareketle birlikte birikiminiz değer kazandı.'
            : 'With recent exchange rate movements, your savings increased in value.',
      );
    }
  }

  /// Returns cached rates if fresh (<12h), otherwise fetches live rates from open FX API
  static Future<CurrencyRates> getExchangeRates() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final int lastTimeMs = prefs.getInt(_timeKey) ?? 0;
      final DateTime lastFetched = DateTime.fromMillisecondsSinceEpoch(lastTimeMs);
      final String? cachedJson = prefs.getString(_ratesKey);

      CurrencyRates cachedRates = CurrencyRates.defaults;

      if (cachedJson != null) {
        try {
          final Map<String, dynamic> data = jsonDecode(cachedJson) as Map<String, dynamic>;
          final Map<String, double> parsed = <String, double>{};
          data.forEach((String key, dynamic value) {
            if (value is num) {
              parsed[key.toUpperCase()] = value.toDouble();
            }
          });
          cachedRates = CurrencyRates(
            rates: parsed,
            lastFetched: lastFetched,
          );
          _cachedRates = cachedRates;
          if (DateTime.now().difference(lastFetched) < _ttl) {
            return cachedRates;
          }
        } catch (_) {
          // Fallback on parse error
        }
      }

      // Try fetching live rates from open FX API
      final Uri url = Uri.parse('https://open.er-api.com/v6/latest/TRY');
      final http.Response response = await http.get(url).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body) as Map<String, dynamic>;
        final Map<String, dynamic> ratesJson = body['rates'] as Map<String, dynamic>;

        final Map<String, double> parsedRates = <String, double>{};
        ratesJson.forEach((String key, dynamic value) {
          if (value is num) {
            parsedRates[key.toUpperCase()] = value.toDouble();
          }
        });

        // Calculate GOLD / Gram Altın rate from XAU (Troy Oz) if present
        if (parsedRates.containsKey('XAU') && parsedRates['XAU']! > 0) {
          parsedRates['GOLD'] = parsedRates['XAU']! / 31.1034768;
        } else {
          parsedRates['GOLD'] = 0.00033;
        }

        final DateTime now = DateTime.now();
        await prefs.setString(_ratesKey, jsonEncode(parsedRates));
        await prefs.setInt(_timeKey, now.millisecondsSinceEpoch);

        final CurrencyRates freshRates = CurrencyRates(
          rates: parsedRates,
          lastFetched: now,
        );

        if (cachedRates.lastFetched.millisecondsSinceEpoch > 0) {
          await checkAndDispatchFxShiftNotification(cachedRates, freshRates);
        }

        _cachedRates = freshRates;
        return freshRates;
      }
    } catch (_) {
      // Fallback on network timeout/failure
    }

    return _cachedRates;
  }

  /// Force-refreshes live exchange rates from FX API ignoring cache TTL
  static Future<CurrencyRates> forceRefresh() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final Uri url = Uri.parse('https://open.er-api.com/v6/latest/TRY');
      final http.Response response = await http.get(url).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body) as Map<String, dynamic>;
        final Map<String, dynamic> ratesJson = body['rates'] as Map<String, dynamic>;

        final Map<String, double> parsedRates = <String, double>{};
        ratesJson.forEach((String key, dynamic value) {
          if (value is num) {
            parsedRates[key.toUpperCase()] = value.toDouble();
          }
        });

        if (parsedRates.containsKey('XAU') && parsedRates['XAU']! > 0) {
          parsedRates['GOLD'] = parsedRates['XAU']! / 31.1034768;
        } else {
          parsedRates['GOLD'] = 0.00033;
        }

        final DateTime now = DateTime.now();
        await prefs.setString(_ratesKey, jsonEncode(parsedRates));
        await prefs.setInt(_timeKey, now.millisecondsSinceEpoch);

        final CurrencyRates freshRates = CurrencyRates(
          rates: parsedRates,
          lastFetched: now,
        );

        _cachedRates = freshRates;
        return freshRates;
      }
    } catch (_) {}
    return getExchangeRates();
  }

  /// Quietly fetches and caches exchange rates on app launch
  static Future<void> precacheOnAppLaunch() async {
    try {
      await getExchangeRates();
    } catch (_) {}
  }

  /// Evicts live and cached exchange rates from memory and persistent storage
  static Future<void> clearRatesAndCache() async {
    _cachedRates = CurrencyRates.defaults;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_ratesKey);
      await prefs.remove(_timeKey);
    } catch (e) {
      debugPrint("CurrencyRateService clearCache error: $e");
    }
  }
}
