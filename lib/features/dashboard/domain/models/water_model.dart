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
  bool isReminderEnabled = false;
  int reminderHour = 21;
  int reminderMinute = 0;
}
