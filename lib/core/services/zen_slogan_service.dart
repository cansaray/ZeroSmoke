import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../localization/locale_provider.dart';
import '../../features/dashboard/domain/models/zen_slogan.dart';

final Provider<ZenSloganService> zenSloganServiceProvider =
    Provider<ZenSloganService>((ProviderRef<ZenSloganService> ref) {
  final String activeLanguageCode = ref.watch(localeProvider).languageCode;
  return ZenSloganService(activeLanguageCode);
});

class ZenSloganService {
  final String activeLanguageCode;
  final Map<String, List<ZenSlogan>> _cachedSlogansMap =
      <String, List<ZenSlogan>>{};

  ZenSloganService([this.activeLanguageCode = 'tr']);

  /// Asynchronously loads slogans for the given locale or active locale from JSON asset.
  Future<List<ZenSlogan>> getSlogans({String? langCode}) async {
    final String targetLang = (langCode ?? activeLanguageCode).toLowerCase();

    if (_cachedSlogansMap.containsKey(targetLang)) {
      return _cachedSlogansMap[targetLang]!;
    }

    List<ZenSlogan> list =
        await _loadSlogansFromAsset('assets/zen_slogans_$targetLang.json');
    if (list.isEmpty) {
      list = await _loadSlogansFromAsset('assets/zen_slogans_tr.json');
    }

    _cachedSlogansMap[targetLang] = list;
    return list;
  }

  Future<List<ZenSlogan>> _loadSlogansFromAsset(String assetPath) async {
    try {
      final String jsonString = await rootBundle.loadString(assetPath);
      final dynamic decoded = json.decode(jsonString);
      if (decoded is Map && decoded.containsKey('zen_slogans')) {
        final dynamic rawList = decoded['zen_slogans'];
        if (rawList is List) {
          return rawList
              .map((dynamic item) =>
                  ZenSlogan.fromJson(item as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('ZenSloganService: Error loading $assetPath: $e');
    }
    return <ZenSlogan>[];
  }

  /// Selects a random slogan from the slogan list.
  Future<ZenSlogan?> getRandomSlogan({String? langCode}) async {
    final List<ZenSlogan> slogans = await getSlogans(langCode: langCode);
    if (slogans.isEmpty) return null;

    final Random random = Random();
    return slogans[random.nextInt(slogans.length)];
  }
}
