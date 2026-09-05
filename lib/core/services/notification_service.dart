import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _moodChannelId = 'daily_mood_channel_v2';
  static const String _moodChannelName = 'Günlük Duygu Durumu Bildirimleri';
  static const String _moodChannelDesc =
      'Her gün belirli saatlerde irade ve mod kontrolü hatırlatması gönderir.';

  static const List<int> _moodNotificationIds = <int>[101, 102, 103, 104];
  static const String _keyCustomTimes = 'custom_notification_times_v1';

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationResponse,
    );

    // Request Android 13+ Notification Permissions
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }
  }

  @pragma('vm:entry-point')
  static void _onBackgroundNotificationResponse(NotificationResponse response) {
    _handleActionResponse(response);
  }

  static void _onNotificationResponse(NotificationResponse response) {
    _handleActionResponse(response);
  }

  static Future<void> _handleActionResponse(NotificationResponse response) async {
    final String? actionId = response.actionId;
    if (actionId == 'action_strong') {
      await _recordMoodFromNotification('Güçlü', '😎', 4);
    } else if (actionId == 'action_determined') {
      await _recordMoodFromNotification('Kararlı', '😤', 3);
    }
  }

  static Future<void> _recordMoodFromNotification(String label, String emoji, int level) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // 1. General mood history
    final List<String> rawHistory = prefs.getStringList('user_mood_history_v1') ?? <String>[];
    final Map<String, dynamic> entry = <String, dynamic>{
      'timestamp': DateTime.now().toIso8601String(),
      'label': label,
      'emoji': emoji,
      'level': level,
    };
    rawHistory.add(json.encode(entry));
    await prefs.setStringList('user_mood_history_v1', rawHistory);

    // 2. Positive dates history for streak engine
    final List<String> positiveDates = prefs.getStringList('willpower_positive_dates_v1') ?? <String>[];
    final DateTime now = DateTime.now();
    final String todayIso = DateTime(now.year, now.month, now.day).toIso8601String();
    if (!positiveDates.contains(todayIso)) {
      positiveDates.add(todayIso);
      await prefs.setStringList('willpower_positive_dates_v1', positiveDates);
    }

    // 3. Suppress closest upcoming notification
    await suppressUpcomingMoodReminderForSlot(DateTime.now());
  }

  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  /// Loads custom notification times or defaults to [09:00, 13:00, 18:00, 22:00]
  static Future<List<TimeOfDay>> loadCustomNotificationTimes() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String>? raw = prefs.getStringList(_keyCustomTimes);
    if (raw != null && raw.length == 4) {
      return raw.map((String s) {
        final List<String> parts = s.split(':');
        return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      }).toList();
    }
    return const <TimeOfDay>[
      TimeOfDay(hour: 9, minute: 0),
      TimeOfDay(hour: 13, minute: 0),
      TimeOfDay(hour: 18, minute: 0),
      TimeOfDay(hour: 22, minute: 0),
    ];
  }

  /// Saves custom notification times and reschedules daily alarms
  static Future<void> saveCustomNotificationTimes(List<TimeOfDay> times) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> raw = times.map((TimeOfDay t) => '${t.hour}:${t.minute}').toList();
    await prefs.setStringList(_keyCustomTimes, raw);
    await scheduleDailyMoodNotifications();
  }

  /// Schedules 4 quad-daily recurring mood check-in notifications with Quick Action Buttons
  static Future<void> scheduleDailyMoodNotifications() async {
    await cancelDailyMoodNotifications();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      _moodChannelId,
      _moodChannelName,
      channelDescription: _moodChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'action_strong',
          '😎 Güçlü',
          showsUserInterface: true,
        ),
        AndroidNotificationAction(
          'action_determined',
          '😤 Kararlı',
          showsUserInterface: true,
        ),
      ],
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    const String title = "ZeroSmoke • Günlük Duygu Durumu";
    const String body =
        "Bugün nasıl hissediyorsun kendini? İradeni kaydet ve yolculuğunu güçlendir.";

    final List<TimeOfDay> checkInTimes = await loadCustomNotificationTimes();

    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    bool canScheduleExact = false;
    if (androidImplementation != null) {
      try {
        canScheduleExact = await androidImplementation.canScheduleExactNotifications() ?? false;
      } catch (_) {
        canScheduleExact = false;
      }
    }

    final AndroidScheduleMode scheduleMode = canScheduleExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    for (int i = 0; i < checkInTimes.length; i++) {
      final int notificationId = _moodNotificationIds[i];
      final TimeOfDay time = checkInTimes[i];

      try {
        await _notificationsPlugin.zonedSchedule(
          notificationId,
          title,
          body,
          _nextInstanceOfTime(time.hour, time.minute),
          platformDetails,
          androidScheduleMode: scheduleMode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (e) {
        debugPrint("Error scheduling mood notification $notificationId: $e");
      }
    }
  }

  /// Adaptive Quiet Hours Engine (Anti-Spam Logic)
  /// Suppresses the upcoming notification if the user logged their mood manually within an active window
  static Future<void> suppressUpcomingMoodReminderForSlot(DateTime moodLoggedTime) async {
    final List<TimeOfDay> customTimes = await loadCustomNotificationTimes();

    for (int i = 0; i < customTimes.length; i++) {
      final TimeOfDay time = customTimes[i];
      final DateTime slotToday = DateTime(
        moodLoggedTime.year,
        moodLoggedTime.month,
        moodLoggedTime.day,
        time.hour,
        time.minute,
      );

      final Duration difference = slotToday.difference(moodLoggedTime);

      // If user logged mood within 2.5 hours BEFORE scheduled slot time, cancel this slot's notification today
      if (difference.inMinutes >= 0 && difference.inMinutes <= 150) {
        final int notificationId = _moodNotificationIds[i];
        await _notificationsPlugin.cancel(notificationId);
        debugPrint("Adaptive Quiet Hours: Suppressed notification $notificationId for slot ${time.hour}:${time.minute}");
        break;
      }
    }
  }

  /// Cancels all 4 scheduled quad-daily mood check-in notifications
  static Future<void> cancelDailyMoodNotifications() async {
    for (final int id in _moodNotificationIds) {
      await _notificationsPlugin.cancel(id);
    }
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'milestone_channel',
      'Milestone Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await _notificationsPlugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
    );
  }
}
