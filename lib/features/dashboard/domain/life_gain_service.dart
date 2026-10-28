import 'package:intl/intl.dart';
import '../../../core/localization/dynamic_translations.dart';

class LifeGainItem {
  final int index;
  final String fallbackTitle;
  final String icon;
  final int minutesRequired;

  LifeGainItem({
    required this.index,
    required this.fallbackTitle,
    required this.icon,
    required this.minutesRequired,
  });

  String get title {
    final String activeLang = Intl.defaultLocale ?? 'tr';
    return DynamicTranslations.get(activeLang, 'life_gain_$index');
  }
}

class LifeGainService {
  static final List<LifeGainItem> _items = <LifeGainItem>[
    LifeGainItem(index: 0, fallbackTitle: "Güzel bir sabah kahvesi içebilirsin ☕", icon: "☕", minutesRequired: 15),
    LifeGainItem(index: 1, fallbackTitle: "Kısa bir yürüyüş yapabilirsin 🚶", icon: "🚶", minutesRequired: 30),
    LifeGainItem(index: 2, fallbackTitle: "Sevdiğin bir albümü dinleyebilirsin 🎵", icon: "🎵", minutesRequired: 45),
    LifeGainItem(index: 3, fallbackTitle: "Harika bir film izleyebilirsin 🎬", icon: "🎬", minutesRequired: 120),
    LifeGainItem(index: 4, fallbackTitle: "Derin bir uyku çekebilirsin 😴", icon: "😴", minutesRequired: 480),
    LifeGainItem(index: 5, fallbackTitle: "Bir kitap bitirebilirsin 📚", icon: "📚", minutesRequired: 600),
    LifeGainItem(index: 6, fallbackTitle: "Hafta sonu kaçamağı yapabilirsin 🏖️", icon: "🏖️", minutesRequired: 2880),
    LifeGainItem(index: 7, fallbackTitle: "Yeni bir hobi edinebilirsin 🎨", icon: "🎨", minutesRequired: 10000),
    LifeGainItem(index: 8, fallbackTitle: "Dünya turuna çıkabilirsin ✈️", icon: "✈️", minutesRequired: 43200),
  ];

  static List<LifeGainItem> getPossibleActivities(int totalMinutes) {
    return _items.where((LifeGainItem item) => totalMinutes >= item.minutesRequired).toList().reversed.toList();
  }

  static LifeGainItem? getNextGoal(int totalMinutes) {
    try {
      return _items.firstWhere((LifeGainItem item) => item.minutesRequired > totalMinutes);
    } catch (_) {
      return null;
    }
  }
}
