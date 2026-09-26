import 'package:isar/isar.dart';

part 'water_model.g.dart';

@collection
class WaterLog {
  Id id = Isar.autoIncrement;

  int amount = 0; // in ml
  late DateTime timestamp;

  @Index()
  late String dateString; // 'YYYY-MM-DD'
}

@collection
class WaterSettings {
  Id id = Isar.autoIncrement;

  int dailyTargetMl = 2500;

  // Legacy field
  bool isReminderEnabled = false;
  int reminderHour = 21;
  int reminderMinute = 0;

  // 1. Periodic / Interval Water Reminder (Periyodik Su Hatırlatıcı)
  bool isIntervalReminderEnabled = false;
  int intervalHours = 1; // e.g. 1, 2, 3, or 4 hours

  // 2. Goal Progress Target Time Notification (Hedef Kontrol Bildirimi)
  bool isGoalCheckReminderEnabled = false;
  int goalCheckHour = 20; // Default 20:00 (8 PM)
  int goalCheckMinute = 0;
}
