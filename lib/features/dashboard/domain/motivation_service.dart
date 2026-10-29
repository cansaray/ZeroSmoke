import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/dynamic_translations.dart';

class MotivationService {
  static final Map<String, List<MotivationItem>> _cachedItemsMap = {};

  static const List<Map<String, String>> kMultiLingualQuotes = <Map<String, String>>[
    <String, String>{
      "en": "Discipline is choosing between what you want now and what you want most.",
      "tr": "Disiplin, şimdi istediğin şey ile en çok istediğin şey arasında seçim yapmaktır.",
    },
    <String, String>{
      "en": "Small daily improvements over time lead to stunning results.",
      "tr": "Zaman içinde yapılan küçük günlük gelişmeler, göz alıcı sonuçlara yol açar.",
    },
    <String, String>{
      "en": "Your body can stand almost anything. It’s your mind that you have to convince.",
      "tr": "Vücudun neredeyse her şeye dayanabilir; ikna etmen gereken zihnindir.",
    },
    <String, String>{
      "en": "Mastery isn't about being the best. It's about being better than you were yesterday.",
      "tr": "Ustalık en iyi olmakla ilgili değildir; dünkünden daha iyi olmakla ilgilidir.",
    },
    <String, String>{
      "en": "Energy flows where attention goes. Fuel your body for maximum output.",
      "tr": "Enerji, dikkatin gittiği yere akar. Maksimum performans için vücudunu doğru besle.",
    },
    <String, String>{
      "en": "Action is the foundational key to all success.",
      "tr": "Eylem, tüm başarıların temel anahtarıdır.",
    },
    <String, String>{
      "en": "Push harder than yesterday if you want a different tomorrow.",
      "tr": "Yarın farklı bir şey istiyorsan, dünden  daha fazla zorla.",
    },
    <String, String>{
      "en": "Consistency beats intensity when intensity is inconsistent.",
      "tr": "Yoğunluk istikrarsız olduğunda, süreklilik her zaman yoğunluğu yener.",
    },
    <String, String>{
      "en": "You don't get what you wish for. You get what you work for.",
      "tr": "Dilediğini değil, uğruna çalıştığını alırsın.",
    },
    <String, String>{
      "en": "Pain is temporary. Pride is forever.",
      "tr": "Acı geçicidir, gurur kalıcıdır.",
    },
    <String, String>{
      "en": "Build a body that works as hard as your ambition.",
      "tr": "Hırsın kadar sıkı çalışan bir vücut inşa et.",
    },
    <String, String>{
      "en": "The only bad workout is the one that didn't happen.",
      "tr": "Tek kötü antrenman, hiç yapılmayandır.",
    },
    <String, String>{
      "en": "Excellence is not an act, but a habit.",
      "tr": "Mükemmellik bir eylem değil, bir alışkanlıktır.",
    }
  ];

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
    final List<MotivationItem> items = getAllItems(activeLang);
    if (items.isEmpty) {
      return MotivationItem(
        title: DynamicTranslations.get(activeLang, 'category_motivation'),
        content: DynamicTranslations.get(activeLang, 'motivation_content_fallback'),
        category: "motivasyon",
      );
    }
    final Random random = Random();
    return items[random.nextInt(items.length)];
  }

  static List<MotivationItem> getAllItems([String? langCode]) {
    final String activeLang = langCode ?? Intl.defaultLocale ?? 'tr';
    final List<MotivationItem> cached = _cachedItemsMap[activeLang] ?? <MotivationItem>[];
    
    final List<MotivationItem> extraItems = kMultiLingualQuotes.map((Map<String, String> qMap) {
      final String text = qMap[activeLang] ?? qMap['en'] ?? qMap['tr'] ?? '';
      return MotivationItem(
        title: DynamicTranslations.get(activeLang, 'category_motivation'),
        content: text,
        category: 'motivasyon',
      );
    }).toList();

    return <MotivationItem>[...extraItems, ...cached];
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
