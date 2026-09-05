import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _moodChannelId = 'daily_mood_channel';
  static const String _moodChannelName = 'Günlük Duygu Durumu Bildirimleri';
  static const String _moodChannelDesc =
      'Her gün belirli saatlerde irade ve mod kontrolü hatırlatması gönderir.';

  static const List<int> _moodNotificationIds = <int>[101, 102, 103, 104];

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(initializationSettings);

    // Request Android 13+ Notification Permissions (Standard in-app dialog)
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }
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

  /// Schedules 4 quad-daily recurring mood check-in notifications (09:00, 13:00, 18:00, 22:00)
  static Future<void> scheduleDailyMoodNotifications() async {
    await cancelDailyMoodNotifications();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      _moodChannelId,
      _moodChannelName,
      channelDescription: _moodChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    const String title = "ZeroSmoke • Günlük Duygu Durumu";
    const String body =
        "Bugün nasıl hissediyorsun kendini? İradeni kaydet ve yolculuğunu güçlendir.";

    const List<List<int>> checkInTimes = <List<int>>[
      <int>[9, 0],   // Morning 09:00
      <int>[13, 0],  // Noon 13:00
      <int>[18, 0],  // Evening 18:00
      <int>[22, 0],  // Night 22:00
    ];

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
      final int hour = checkInTimes[i][0];
      final int minute = checkInTimes[i][1];

      try {
        await _notificationsPlugin.zonedSchedule(
          notificationId,
          title,
          body,
          _nextInstanceOfTime(hour, minute),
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
