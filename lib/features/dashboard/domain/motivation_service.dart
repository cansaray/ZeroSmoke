import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';

class MotivationService {
  static List<MotivationItem>? _cachedItems;

  static Future<void> initialize() async {
    if (_cachedItems != null) return;
    try {
      final String response = await rootBundle.loadString('assets/tactical_quotes.json');
      final List<dynamic> data = json.decode(response);
      _cachedItems = data.map((json) => MotivationItem.fromJson(json)).toList();
    } catch (e) {
      // Fallback items in case of error
      _cachedItems = <MotivationItem>[
        MotivationItem(
          title: "Pratik İpucu",
          content: "Canın çok sigara istediğinde 1 dakika boyunca derin nefes egzersizi yap.",
          category: "İpucu",
        ),
      ];
    }
  }

  static MotivationItem getDailyMotivation() {
    if (_cachedItems == null || _cachedItems!.isEmpty) {
      return MotivationItem(
        title: "Günün Sözü",
        content: "Bugün attığın her temiz adım, gelecekteki özgür nefesinin temelidir.",
        category: "motivasyon",
      );
    }
    final Random random = Random();
    return _cachedItems![random.nextInt(_cachedItems!.length)];
  }

  static List<MotivationItem> getAllItems() {
    if (_cachedItems == null || _cachedItems!.isEmpty) {
      return <MotivationItem>[
        MotivationItem(
          title: "Günün Sözü",
          content: "Bugün attığın her temiz adım, gelecekteki özgür nefesinin temelidir.",
          category: "motivasyon",
        ),
      ];
    }
    return _cachedItems!;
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

  factory MotivationItem.fromJson(Map<String, dynamic> json) {
    final String category = json['category'] ?? 'Gelişim';
    final String title = _getTitleForCategory(category);
    
    return MotivationItem(
      title: title,
      content: json['text'] ?? '',
      category: category,
    );
  }

  static String _getTitleForCategory(String category) {
    switch (category) {
      case 'motivasyon':
        return 'Günün Motivasyonu';
      case 'saglik':
        return 'Sağlık Kazanımı';
      case 'dogacevre':
        return 'Ağaçların Dünyası';
      case 'kisiselgelisim':
        return 'Günün Sözü';
      case 'bilgi':
        return 'Biliyor muydunuz?';
      default:
        return 'Günün Mesajı';
    }
  }
}
