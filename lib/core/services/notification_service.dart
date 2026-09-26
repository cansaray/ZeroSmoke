import 'dart:convert';
import 'dart:math' as math;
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
  static const String _keyCopyPresets = 'custom_notification_copy_presets_v1';

  static const List<String> _defaultCopyPresets = <String>[
    "Bugün nasıl hissediyorsun kendini? İradeni kaydet ve yolculuğunu güçlendir.",
    "Her nefes yeni bir başlangıç. İradeni seç ve özgürleş.",
    "Bugün atacağın kararlı bir adım, yarınki özgürlüğünün mimarıdır.",
    "Dumanı değil, yaşamın canlı renklerini kucakla.",
  ];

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
    return _adjustForSleepCycle(scheduledDate);
  }

  /// Sleep Cycle Smart Deferral Engine:
  /// Defers alarms scheduled during night quiet hours (23:00 - 07:00) to morning 08:30 wake-up time
  static tz.TZDateTime _adjustForSleepCycle(tz.TZDateTime scheduledDate) {
    final int hour = scheduledDate.hour;
    if (hour >= 23 || hour < 7) {
      tz.TZDateTime deferredDate = tz.TZDateTime(
        tz.local,
        scheduledDate.year,
        scheduledDate.month,
        scheduledDate.day,
        8,
        30,
      );
      if (deferredDate.isBefore(tz.TZDateTime.now(tz.local))) {
        deferredDate = deferredDate.add(const Duration(days: 1));
      }
      debugPrint("Sleep Cycle Smart Deferral: Night alarm deferred to morning 08:30");
      return deferredDate;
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

  /// Loads custom copywriting slogans
  static Future<List<String>> loadCopyPresets() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String>? saved = prefs.getStringList(_keyCopyPresets);
    if (saved != null && saved.isNotEmpty) {
      return saved;
    }
    return _defaultCopyPresets;
  }

  /// Saves custom copywriting slogans
  static Future<void> saveCopyPresets(List<String> presets) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyCopyPresets, presets);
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

    const String title = "Nefes+ • Günlük Duygu Durumu";
    final List<String> presets = await loadCopyPresets();
    final math.Random random = math.Random();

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
      final String bodySlogan = presets[random.nextInt(presets.length)];

      try {
        await _notificationsPlugin.zonedSchedule(
          notificationId,
          title,
          bodySlogan,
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

  /// Checks if daily water goal (3.0 L) has been reached by evening (20:00+), sends notification if not
  static Future<void> checkAndSendEveningWaterReminder() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final DateTime now = DateTime.now();
      if (now.hour < 20) return;

      final String todayKey = 'water_intake_${now.year}_${now.month}_${now.day}';
      final double todayAmount = prefs.getDouble(todayKey) ?? 0.0;

      if (todayAmount < 3.0) {
        final String lastAlertKey = 'last_water_alert_date_${now.year}_${now.month}_${now.day}';
        final bool alreadyAlerted = prefs.getBool(lastAlertKey) ?? false;

        if (!alreadyAlerted) {
          await showNotification(
            id: 999,
            title: "💧 Su Hedefi Hatırlatması",
            body: "Bugünkü 3 Litre su hedefine henüz ulaşmadın (${(todayAmount * 1000).toInt()} ml içildi). Sağlıklı bir yaşam için suyunu tamamla!",
          );
          await prefs.setBool(lastAlertKey, true);
        }
      }
    } catch (e) {
      debugPrint("Error checking evening water reminder: $e");
    }
  }

  // --- Water Reminder Notifications Engine ---
  static const String _waterChannelId = 'water_reminder_channel_v1';
  static const String _waterChannelName = 'Su Takibi Bildirimleri';
  static const String _waterChannelDesc =
      'Periyodik su içme ve günlük hedef kontrolü bildirimleri gönderir.';

  static const List<int> _waterIntervalIds = <int>[301, 302, 303, 304, 305, 306, 307, 308, 309, 310];
  static const int _waterGoalCheckId = 320;

  /// Schedules or cancels periodic interval water notifications
  static Future<void> scheduleWaterIntervalNotifications({
    required int intervalHours,
    required bool enabled,
  }) async {
    for (final int id in _waterIntervalIds) {
      await _notificationsPlugin.cancel(id);
    }

    if (!enabled || intervalHours <= 0) return;

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      _waterChannelId,
      _waterChannelName,
      channelDescription: _waterChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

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

    // Daytime hours: 09:00 to 21:00
    int slotIndex = 0;
    for (int hour = 9; hour <= 21; hour += intervalHours) {
      if (slotIndex >= _waterIntervalIds.length) break;
      final int notificationId = _waterIntervalIds[slotIndex];

      try {
        await _notificationsPlugin.zonedSchedule(
          notificationId,
          "Su İçme Zamanı! 💧",
          "Vücudunu nemli ve sağlıklı tut. Bir bardak taze su içme vakti!",
          _nextInstanceOfTime(hour, 0),
          platformDetails,
          androidScheduleMode: scheduleMode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
        slotIndex++;
      } catch (e) {
        debugPrint("Error scheduling water interval notification $notificationId: $e");
      }
    }
  }

  /// Schedules or cancels end-of-day goal check notification
  static Future<void> scheduleWaterGoalCheckNotification({
    required int hour,
    required int minute,
    required bool enabled,
  }) async {
    await _notificationsPlugin.cancel(_waterGoalCheckId);

    if (!enabled) return;

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      _waterChannelId,
      _waterChannelName,
      channelDescription: _waterChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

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

    try {
      await _notificationsPlugin.zonedSchedule(
        _waterGoalCheckId,
        "Günlük Su Hedefi Kontrolü 💧",
        "Bugün henüz hedefine ulaşamadın. Gün bitmeden taze bir bardak su almayı unutma!",
        _nextInstanceOfTime(hour, minute),
        platformDetails,
        androidScheduleMode: scheduleMode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint("Error scheduling water goal check notification: $e");
    }
  }
}
