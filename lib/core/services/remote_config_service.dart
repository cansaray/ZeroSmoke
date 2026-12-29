import 'dart:convert';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/quote.dart';
import '../models/seasonal_config.dart';

final Provider<RemoteConfigService> remoteConfigServiceProvider = Provider<RemoteConfigService>((ProviderRef<RemoteConfigService> ref) => RemoteConfigService());

class RemoteConfigService {
  static const String _kQuotesKey = 'motivation_quotes';
  static const String _kSeasonalConfigKey = 'seasonal_config';

  FirebaseRemoteConfig? get _remoteConfig {
    if (kIsWeb) return null;
    try {
      return FirebaseRemoteConfig.instance;
    } catch (_) {
      return null;
    }
  }

  Future<void> initialize() async {
    final FirebaseRemoteConfig? rc = _remoteConfig;
    if (rc == null) return;
    try {
      await rc.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(minutes: 1),
        minimumFetchInterval: kDebugMode ? const Duration(minutes: 5) : const Duration(hours: 12),
      ));

      await rc.setDefaults(<String, dynamic>{
        _kQuotesKey: '[]',
        _kSeasonalConfigKey: json.encode(<String, Object>{
          'theme_name': 'default',
          'is_special_event': false,
        }),
      });

      await fetchAndActivate();
    } catch (e) {
      debugPrint('RemoteConfig initialization failed: $e');
    }
  }

  Future<bool> fetchAndActivate() async {
    final FirebaseRemoteConfig? rc = _remoteConfig;
    if (rc == null) return false;
    try {
      return await rc.fetchAndActivate();
    } catch (e) {
      debugPrint('RemoteConfig fetch failed: $e');
      return false;
    }
  }

  List<Quote> getRemoteQuotes() {
    final FirebaseRemoteConfig? rc = _remoteConfig;
    if (rc == null) return <Quote>[];
    final String quotesJson = rc.getString(_kQuotesKey);
    if (quotesJson.isEmpty || quotesJson == '[]') return <Quote>[];

    try {
      final List<dynamic> decoded = json.decode(quotesJson);
      return decoded.map((item) => Quote.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('Error parsing remote quotes: $e');
      return <Quote>[];
    }
  }

  SeasonalConfig getSeasonalConfig() {
    final FirebaseRemoteConfig? rc = _remoteConfig;
    if (rc == null) return SeasonalConfig(themeName: 'default');
    final String configJson = rc.getString(_kSeasonalConfigKey);
    try {
      final Map<String, dynamic> decoded = json.decode(configJson);
      return SeasonalConfig.fromJson(decoded);
    } catch (e) {
      debugPrint('Error parsing seasonal config: $e');
      return SeasonalConfig(themeName: 'default');
    }
  }
}
