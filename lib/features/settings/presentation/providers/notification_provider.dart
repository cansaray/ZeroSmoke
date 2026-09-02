import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/notification_settings.dart';

class NotificationNotifier extends StateNotifier<NotificationSettings> {
  NotificationNotifier() : super(NotificationSettings());

  void toggleMilestones(bool value) {
    state = state.copyWith(milestonesEnabled: value);
  }
}

final StateNotifierProvider<NotificationNotifier, NotificationSettings> notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationSettings>((ref) {
  return NotificationNotifier();
});
