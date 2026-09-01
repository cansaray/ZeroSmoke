class MoneyComparisonItem {
  final String title;
  final String icon;
  final double minAmount;

  MoneyComparisonItem({
    required this.title,
    required this.icon,
    required this.minAmount,
  });
}

class MoneyComparisonService {
  static final List<MoneyComparisonItem> _items = <MoneyComparisonItem>[
    MoneyComparisonItem(title: "Bir fincan kahve ☕", icon: "☕", minAmount: 80),
    MoneyComparisonItem(title: "Sinema bileti 🍿", icon: "🍿", minAmount: 200),
    MoneyComparisonItem(title: "Güzel bir akşam yemeği 🍝", icon: "🍝", minAmount: 600),
    MoneyComparisonItem(title: "Yeni bir spor ayakkabı 👟", icon: "👟", minAmount: 2500),
    MoneyComparisonItem(title: "Haftalık mutfak alışverişi 🛒", icon: "🛒", minAmount: 4000),
    MoneyComparisonItem(title: "Kısa bir hafta sonu tatili ✈️", icon: "✈️", minAmount: 10000),
    MoneyComparisonItem(title: "Yeni nesil oyun konsolu 🎮", icon: "🎮", minAmount: 25000),
    MoneyComparisonItem(title: "Harika bir yurt dışı turu 🌍", icon: "🌍", minAmount: 60000),
    MoneyComparisonItem(title: "Sıfır kilometre bir motosiklet 🏍️", icon: "🏍️", minAmount: 150000),
    MoneyComparisonItem(title: "Küçük bir şehir arabası 🚗", icon: "🚗", minAmount: 800000),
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
