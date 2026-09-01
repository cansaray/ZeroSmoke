import 'dart:developer' as developer;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'willpower_provider.g.dart';

enum WillpowerCategory {
  sharing,      // Social sharing
  healthGains,  // Completing health milestones
  streak,       // Daily streaks
  sos,          // Resisting urges
  challenge     // Future challenges
}

class WillpowerEvent {
  final WillpowerCategory category;
  final int points;
  final DateTime timestamp;
  final String description;

  WillpowerEvent({
    required this.category,
    required this.points,
    required this.timestamp,
    required this.description,
  });
}

@riverpod
class WillpowerPointsNotifier extends _$WillpowerPointsNotifier {
  @override
  int build() {
    // In a real app, this would be loaded from a database (Isar/Firestore)
    return 0; 
  }

  void addPoints(WillpowerCategory category, int amount, String description) {
    state = state + amount;
    
    // Future: Persistence logic (Isar.saveEvent, sync to Firestore)
    // Future: Trigger animations or notifications
    developer.log("Willpower Gain: +$amount points in category ${category.name} ($description)");
  }
}
