class LifeGainItem {
  final String title;
  final String icon;
  final int minutesRequired;

  LifeGainItem({
    required this.title,
    required this.icon,
    required this.minutesRequired,
  });
}

class LifeGainService {
  static final List<LifeGainItem> _items = <LifeGainItem>[
    LifeGainItem(title: "Güzel bir sabah kahvesi içebilirsin ☕", icon: "☕", minutesRequired: 15),
    LifeGainItem(title: "Kısa bir yürüyüş yapabilirsin 🚶", icon: "🚶", minutesRequired: 30),
    LifeGainItem(title: "Sevdiğin bir albümü dinleyebilirsin 🎵", icon: "🎵", minutesRequired: 45),
    LifeGainItem(title: "Harika bir film izleyebilirsin 🎬", icon: "🎬", minutesRequired: 120),
    LifeGainItem(title: "Derin bir uyku çekebilirsin 😴", icon: "😴", minutesRequired: 480),
    LifeGainItem(title: "Bir kitap bitirebilirsin 📚", icon: "📚", minutesRequired: 600),
    LifeGainItem(title: "Hafta sonu kaçamağı yapabilirsin 🏖️", icon: "🏖️", minutesRequired: 2880),
    LifeGainItem(title: "Yeni bir hobi edinebilirsin 🎨", icon: "🎨", minutesRequired: 10000),
    LifeGainItem(title: "Dünya turuna çıkabilirsin ✈️", icon: "✈️", minutesRequired: 43200),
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
