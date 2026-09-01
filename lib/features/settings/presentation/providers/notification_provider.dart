import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/notification_settings.dart';

class NotificationNotifier extends StateNotifier<NotificationSettings> {
  NotificationNotifier() : super(NotificationSettings());

  void toggleMotivation(bool value) {
    state = state.copyWith(motivationEnabled: value);
  }

  void toggleMilestones(bool value) {
    state = state.copyWith(milestonesEnabled: value);
  }

  void toggleCareReminders(bool value) {
    state = state.copyWith(careRemindersEnabled: value);
  }

  void toggleSystemUpdates(bool value) {
    state = state.copyWith(systemUpdatesEnabled: value);
  }
}

final StateNotifierProvider<NotificationNotifier, NotificationSettings> notificationProvider = StateNotifierProvider<NotificationNotifier, NotificationSettings>((StateNotifierProviderRef<NotificationNotifier, NotificationSettings> ref) {
  return NotificationNotifier();
});
