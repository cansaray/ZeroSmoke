import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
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
    if (kIsWeb) return;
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
  }

  /// Requests Android 13+ notification permission politely when the user reaches the dashboard,
  /// so it never interrupts the splash, New Year 2027 intro, or onboarding flow.
  static Future<void> requestPermissionIfNeeded() async {
    if (kIsWeb) return;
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
    if (kIsWeb) return;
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
    if (kIsWeb) return;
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
    if (kIsWeb) return;
    for (final int id in _moodNotificationIds) {
      await _notificationsPlugin.cancel(id);
    }
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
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

  static const String _crisisChannelId = 'crisis_shield_channel_v1';
  static const String _crisisChannelName = 'Kriz Kalkanı Bildirimleri';
  static const String _crisisChannelDesc =
      'Seçtiğiniz kritik kriz saatlerinden 15 dakika önce destek ve motivasyon hatırlatması gönderir.';
  static const List<int> _crisisNotificationIds = <int>[201, 202, 203, 204, 205, 206, 207, 208];

  static ({TimeOfDay time, String trBody, String enBody})? _crisisScheduleFor(String key) {
    final String normalized = key.trim().toLowerCase();
    if (normalized.contains('kahve') || normalized.contains('coffee')) {
      return (
        time: const TimeOfDay(hour: 8, minute: 15),
        trBody: 'Kahve saatin yaklaşıyor! İlk yudumda sigara yerine derin bir nefes al, güne zaferle başla.',
        enBody: 'Coffee time is near! Take a deep breath instead of a puff and start the day victorious.',
      );
    }
    if (normalized.contains('çay') || normalized.contains('mola') || normalized.contains('tea') || normalized.contains('break')) {
      return (
        time: const TimeOfDay(hour: 10, minute: 45),
        trBody: 'Mola vakti yaklaşıyor! Su iç, kısa bir nefes al ve bu molayı dumansız kapat.',
        enBody: 'Break time ahead! Grab some water, take a calm breath, and stay smoke-free.',
      );
    }
    if (normalized.contains('yemek') || normalized.contains('meal')) {
      return (
        time: const TimeOfDay(hour: 12, minute: 45),
        trBody: 'Yemek sonrası isteği sadece 3 dakika sürer. İradenle bu dalgayı kolayca aşabilirsin!',
        enBody: 'Post-meal cravings last only 3 minutes. Ride the wave—you have got this!',
      );
    }
    if (normalized.contains('stres') || normalized.contains('work') || normalized.contains('stress')) {
      return (
        time: const TimeOfDay(hour: 14, minute: 45),
        trBody: 'Stres geçici, özgürlüğün kalıcı! 1 dakikalık nefes egzersiziyle zihnini sıfırla.',
        enBody: 'Stress is temporary, freedom is permanent! Reset your mind with 1 minute of breathing.',
      );
    }
    if (normalized.contains('sıkıntı') || normalized.contains('bored')) {
      return (
        time: const TimeOfDay(hour: 16, minute: 15),
        trBody: 'Can sıkıntısı en büyük tuzaktır. Kısa bir yürüyüş yap veya Nefes+ ilerlemene göz at!',
        enBody: 'Boredom is a classic trigger. Take a quick walk or check your smoke-free progress!',
      );
    }
    if (normalized.contains('trafik') || normalized.contains('sürüş') || normalized.contains('driv')) {
      return (
        time: const TimeOfDay(hour: 17, minute: 45),
        trBody: 'Yolda kriz gelirse sevdiğin bir şarkı aç ve derin nefes al. Direksiyon da irade de sende!',
        enBody: 'If a craving hits while driving, play your favorite song and breathe deep. You are in control!',
      );
    }
    if (normalized.contains('sosyal') || normalized.contains('social')) {
      return (
        time: const TimeOfDay(hour: 19, minute: 45),
        trBody: 'Sosyal ortamlarda "Hayır, bıraktım" demek özgüvenini katlar. Sen artık özgürsün!',
        enBody: 'Saying "No, I quit" in social moments builds massive confidence. Stay proud!',
      );
    }
    if (normalized.contains('gece') || normalized.contains('night')) {
      return (
        time: const TimeOfDay(hour: 22, minute: 0),
        trBody: 'Günü dumansız kapatmak üzeresin! Gece isteğini nefesle yen, sabaha daha güçlü uyan.',
        enBody: 'You are about to finish another smoke-free day! Breathe through tonight and wake up stronger.',
      );
    }
    return null;
  }

  /// Cancels all scheduled proactive crisis-hour notifications
  static Future<void> cancelCrisisHourNotifications() async {
    if (kIsWeb) return;
    for (final int id in _crisisNotificationIds) {
      await _notificationsPlugin.cancel(id);
    }
  }

  /// Schedules daily proactive notifications ~15 minutes ahead of user's chosen crisis triggers
  static Future<void> scheduleCrisisHourNotifications(
    List<String> selectedCrisisHours, {
    bool isTurkish = true,
  }) async {
    if (kIsWeb) return;
    await cancelCrisisHourNotifications();
    if (selectedCrisisHours.isEmpty) return;

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      _crisisChannelId,
      _crisisChannelName,
      channelDescription: _crisisChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);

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

    final String title = isTurkish ? 'Nefes+ • Kriz Kalkanı' : 'Nefes+ • Craving Shield';

    int slotIndex = 0;
    for (final String crisisKey in selectedCrisisHours) {
      if (slotIndex >= _crisisNotificationIds.length) break;
      final ({TimeOfDay time, String trBody, String enBody})? config = _crisisScheduleFor(crisisKey);
      if (config == null) continue;

      final int notificationId = _crisisNotificationIds[slotIndex++];
      try {
        await _notificationsPlugin.zonedSchedule(
          notificationId,
          title,
          isTurkish ? config.trBody : config.enBody,
          _nextInstanceOfTime(config.time.hour, config.time.minute),
          platformDetails,
          androidScheduleMode: scheduleMode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (e) {
        debugPrint('Error scheduling crisis notification $notificationId: $e');
      }
    }
  }

  /// Schedules a one-shot New Year's Eve notification at Dec 31, 2026 23:59:00
  /// inviting the user into the app for the live 10-second 2027 countdown & celebration.
  static Future<void> scheduleNewYear2027CountdownNotification() async {
    if (kIsWeb) return;
    const int notificationId = 2027;
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    final tz.TZDateTime targetTime = tz.TZDateTime(tz.local, 2026, 12, 31, 23, 59);
    if (!targetTime.isAfter(now)) return;

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'new_year_2027_channel_v1',
      '2027 Yeni Yıl Geri Sayımı',
      channelDescription: '2027 yılına 1 dakika kala kutlama geri sayımı hatırlatması gönderir.',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);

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

    try {
      await _notificationsPlugin.zonedSchedule(
        notificationId,
        '✨ 2027\'ye Son 1 Dakika!',
        'Uygulamayı aç! Son 10 saniyeyi birlikte geri sayıp 2027\'ye dumansız girelim 🎉',
        targetTime,
        platformDetails,
        androidScheduleMode: canScheduleExact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('Error scheduling New Year 2027 countdown notification: $e');
    }
  }
}
