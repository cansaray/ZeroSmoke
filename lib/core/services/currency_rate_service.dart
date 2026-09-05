import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CurrencyRates {
  final double tryRate;
  final double usdRate;
  final double eurRate;
  final double gbpRate;
  final DateTime lastFetched;

  const CurrencyRates({
    required this.tryRate,
    required this.usdRate,
    required this.eurRate,
    required this.gbpRate,
    required this.lastFetched,
  });

  static final CurrencyRates defaults = CurrencyRates(
    tryRate: 1.0,
    usdRate: 0.029, // 1 TRY ~ $0.029
    eurRate: 0.027, // 1 TRY ~ €0.027
    gbpRate: 0.023, // 1 TRY ~ £0.023
    lastFetched: DateTime.fromMillisecondsSinceEpoch(0),
  );
}

class CurrencyRateService {
  static const String _ratesKey = 'cached_currency_rates_json';
  static const String _timeKey = 'cached_currency_rates_time';
  static const Duration _ttl = Duration(hours: 12);

  /// Returns cached rates if fresh (<12h), otherwise fetches live rates from open FX API
  static Future<CurrencyRates> getExchangeRates() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final int lastTimeMs = prefs.getInt(_timeKey) ?? 0;
      final DateTime lastFetched = DateTime.fromMillisecondsSinceEpoch(lastTimeMs);
      final String? cachedJson = prefs.getString(_ratesKey);

      // Check if cache is fresh
      if (cachedJson != null && DateTime.now().difference(lastFetched) < _ttl) {
        try {
          final Map<String, dynamic> data = jsonDecode(cachedJson) as Map<String, dynamic>;
          return CurrencyRates(
            tryRate: 1.0,
            usdRate: (data['USD'] as num).toDouble(),
            eurRate: (data['EUR'] as num).toDouble(),
            gbpRate: (data['GBP'] as num).toDouble(),
            lastFetched: lastFetched,
          );
        } catch (_) {
          // Fallback on parse error
        }
      }

      // Try fetching live rates from open FX API
      final Uri url = Uri.parse('https://open.er-api.com/v6/latest/TRY');
      final http.Response response = await http.get(url).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body) as Map<String, dynamic>;
        final Map<String, dynamic> rates = body['rates'] as Map<String, dynamic>;

        final double usd = (rates['USD'] as num).toDouble();
        final double eur = (rates['EUR'] as num).toDouble();
        final double gbp = (rates['GBP'] as num).toDouble();

        final DateTime now = DateTime.now();
        final Map<String, dynamic> toCache = <String, dynamic>{
          'USD': usd,
          'EUR': eur,
          'GBP': gbp,
        };

        await prefs.setString(_ratesKey, jsonEncode(toCache));
        await prefs.setInt(_timeKey, now.millisecondsSinceEpoch);

        return CurrencyRates(
          tryRate: 1.0,
          usdRate: usd,
          eurRate: eur,
          gbpRate: gbp,
          lastFetched: now,
        );
      }
    } catch (_) {
      // Fallback on network timeout/failure
    }

    return CurrencyRates.defaults;
  }

  /// Force-refreshes live exchange rates from FX API ignoring cache TTL
  static Future<CurrencyRates> forceRefresh() async {
    try {
      final Uri url = Uri.parse('https://open.er-api.com/v6/latest/TRY');
      final http.Response response = await http.get(url).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body) as Map<String, dynamic>;
        final Map<String, dynamic> rates = body['rates'] as Map<String, dynamic>;

        final double usd = (rates['USD'] as num).toDouble();
        final double eur = (rates['EUR'] as num).toDouble();
        final double gbp = (rates['GBP'] as num).toDouble();

        final DateTime now = DateTime.now();
        final Map<String, dynamic> toCache = <String, dynamic>{
          'USD': usd,
          'EUR': eur,
          'GBP': gbp,
        };

        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString(_ratesKey, jsonEncode(toCache));
        await prefs.setInt(_timeKey, now.millisecondsSinceEpoch);

        return CurrencyRates(
          tryRate: 1.0,
          usdRate: usd,
          eurRate: eur,
          gbpRate: gbp,
          lastFetched: now,
        );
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
}
