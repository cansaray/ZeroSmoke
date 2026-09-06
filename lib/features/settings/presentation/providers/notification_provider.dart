import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/services/notification_service.dart';
import '../../domain/models/notification_settings.dart';

class NotificationNotifier extends StateNotifier<NotificationSettings> {
  NotificationNotifier() : super(NotificationSettings()) {
    _loadPreferences();
  }

  static const String _keyDailyMood = 'daily_mood_notifications_enabled';
  static const String _keyMilestones = 'milestones_notifications_enabled';

  Future<void> _loadPreferences() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool moodEnabled = prefs.getBool(_keyDailyMood) ?? true;
    final bool milestonesEnabled = prefs.getBool(_keyMilestones) ?? true;

    state = NotificationSettings(
      dailyMoodEnabled: moodEnabled,
      milestonesEnabled: milestonesEnabled,
    );

    if (moodEnabled) {
      await NotificationService.scheduleDailyMoodNotifications();
    } else {
      await NotificationService.cancelDailyMoodNotifications();
    }
  }

  Future<void> toggleDailyMood(bool value) async {
    state = state.copyWith(dailyMoodEnabled: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDailyMood, value);

    if (value) {
      await NotificationService.scheduleDailyMoodNotifications();
    } else {
      await NotificationService.cancelDailyMoodNotifications();
    }
  }

  Future<void> toggleMilestones(bool value) async {
    state = state.copyWith(milestonesEnabled: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyMilestones, value);
  }

  Future<void> toggleNotifications(bool value) async {
    await toggleDailyMood(value);
    await toggleMilestones(value);
  }
}

final StateNotifierProvider<NotificationNotifier, NotificationSettings> notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationSettings>((Ref ref) {
  return NotificationNotifier();
});
