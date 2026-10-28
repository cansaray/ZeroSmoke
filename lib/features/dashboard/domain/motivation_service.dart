import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/dynamic_translations.dart';

class MotivationService {
  static final Map<String, List<MotivationItem>> _cachedItemsMap = {};

  static Future<void> initialize([String? langCode]) async {
    final String activeLang = langCode ?? Intl.defaultLocale ?? 'tr';
    if (_cachedItemsMap.containsKey(activeLang)) return;
    try {
      final String assetPath = 'assets/tactical_quotes_$activeLang.json';
      final String response = await rootBundle.loadString(assetPath);
      final List<dynamic> data = json.decode(response);
      _cachedItemsMap[activeLang] = data.map((json) => MotivationItem.fromJson(json, activeLang)).toList();
    } catch (_) {
      try {
        final String fallbackResponse = await rootBundle.loadString('assets/tactical_quotes_tr.json');
        final List<dynamic> data = json.decode(fallbackResponse);
        _cachedItemsMap[activeLang] = data.map((json) => MotivationItem.fromJson(json, 'tr')).toList();
      } catch (e) {
        _cachedItemsMap[activeLang] = <MotivationItem>[
          MotivationItem(
            title: DynamicTranslations.get(activeLang, 'motivation_title_fallback'),
            content: DynamicTranslations.get(activeLang, 'motivation_content_fallback'),
            category: "tip",
          ),
        ];
      }
    }
  }

  static MotivationItem getDailyMotivation([String? langCode]) {
    final String activeLang = langCode ?? Intl.defaultLocale ?? 'tr';
    final List<MotivationItem>? items = _cachedItemsMap[activeLang];
    if (items == null || items.isEmpty) {
      return MotivationItem(
        title: DynamicTranslations.get(activeLang, 'motivation_quote_title'),
        content: DynamicTranslations.get(activeLang, 'motivation_quote_content'),
        category: "motivasyon",
      );
    }
    final Random random = Random();
    return items[random.nextInt(items.length)];
  }

  static List<MotivationItem> getAllItems([String? langCode]) {
    final String activeLang = langCode ?? Intl.defaultLocale ?? 'tr';
    return _cachedItemsMap[activeLang] ?? <MotivationItem>[];
  }
}

class MotivationItem {
  final String title;
  final String content;
  final String category;

  MotivationItem({
    required this.title,
    required this.content,
    required this.category,
  });

  factory MotivationItem.fromJson(Map<String, dynamic> json, [String? langCode]) {
    final String activeLang = langCode ?? Intl.defaultLocale ?? 'tr';
    final String category = json['category'] ?? 'Gelişim';
    final String title = _getTitleForCategory(category, activeLang);
    
    return MotivationItem(
      title: title,
      content: json['text'] ?? '',
      category: category,
    );
  }

  static String _getTitleForCategory(String category, String langCode) {
    switch (category) {
      case 'motivasyon':
        return DynamicTranslations.get(langCode, 'category_motivation');
      case 'saglik':
        return DynamicTranslations.get(langCode, 'category_health');
      case 'dogacevre':
        return DynamicTranslations.get(langCode, 'category_nature');
      case 'kisiselgelisim':
        return DynamicTranslations.get(langCode, 'category_quote_of_day');
      case 'bilgi':
        return DynamicTranslations.get(langCode, 'category_did_you_know');
      default:
        return DynamicTranslations.get(langCode, 'category_daily_message');
    }
  }
}
