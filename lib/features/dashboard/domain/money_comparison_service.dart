import 'package:intl/intl.dart';
import '../../../core/localization/dynamic_translations.dart';

class MoneyComparisonItem {
  final int index;
  final String fallbackTitle;
  final String icon;
  final double minAmount;

  MoneyComparisonItem({
    required this.index,
    required this.fallbackTitle,
    required this.icon,
    required this.minAmount,
  });

  String get title {
    final String activeLang = Intl.defaultLocale ?? 'tr';
    return DynamicTranslations.get(activeLang, 'money_comp_$index');
  }
}

class MoneyComparisonService {
  static final List<MoneyComparisonItem> _items = <MoneyComparisonItem>[
    MoneyComparisonItem(index: 0, fallbackTitle: "Bir fincan kahve ☕", icon: "☕", minAmount: 80),
    MoneyComparisonItem(index: 1, fallbackTitle: "Sinema bileti 🍿", icon: "🍿", minAmount: 200),
    MoneyComparisonItem(index: 2, fallbackTitle: "Güzel bir akşam yemeği 🍝", icon: "🍝", minAmount: 600),
    MoneyComparisonItem(index: 3, fallbackTitle: "Yeni bir spor ayakkabı 👟", icon: "👟", minAmount: 2500),
    MoneyComparisonItem(index: 4, fallbackTitle: "Haftalık mutfak alışverişi 🛒", icon: "🛒", minAmount: 4000),
    MoneyComparisonItem(index: 5, fallbackTitle: "Kısa bir hafta sonu tatili ✈️", icon: "✈️", minAmount: 10000),
    MoneyComparisonItem(index: 6, fallbackTitle: "Yeni nesil oyun konsolu 🎮", icon: "🎮", minAmount: 25000),
    MoneyComparisonItem(index: 7, fallbackTitle: "Harika bir yurt dışı turu 🌍", icon: "🌍", minAmount: 60000),
    MoneyComparisonItem(index: 8, fallbackTitle: "Sıfır kilometre bir motosiklet 🏍️", icon: "🏍️", minAmount: 150000),
    MoneyComparisonItem(index: 9, fallbackTitle: "Küçük bir şehir arabası 🚗", icon: "🚗", minAmount: 800000),
  ];

  static List<MoneyComparisonItem> getPossiblePurchases(double amount) {
    return _items.where((MoneyComparisonItem item) => amount >= item.minAmount).toList().reversed.toList();
  }

  static MoneyComparisonItem? getNextGoal(double amount) {
    try {
      return _items.firstWhere((MoneyComparisonItem item) => item.minAmount > amount);
    } catch (_) {
      return null;
    }
  }
}
