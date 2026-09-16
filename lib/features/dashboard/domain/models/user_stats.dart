import 'package:isar/isar.dart';

part 'user_stats.g.dart';

enum UserPath {
  active_fighter,
  veteran,
  pure_blood,
}

@collection
class UserStats {
  UserStats();

  Id id = Isar.autoIncrement;

  String? uid;
  late DateTime quitDate;
  late int dailyConsumption;
  late double packetCost;
  late int cigarettesInPacket;
  late int yearsSmoked;

  String? mainMotivation;
  String? criticalCrisisHour;

  String? dreamChestName;
  double? dreamChestCost;

  // Streak PR tracking
  int longestStreakDays = 0;
  double highestSavingsPR = 0.0;

  // Elite Macro Cycle: Total Clean Time (Volume)
  int totalVolumeSeconds = 0;

  // User Path & Shadow Benchmarking
  String userPath = 'active_fighter'; // 'active_fighter', 'veteran', 'pure_blood'
  int userAge = 0;

  @ignore
  UserPath get pathEnum {
    switch (userPath) {
      case 'veteran':
        return UserPath.veteran;
      case 'pure_blood':
        return UserPath.pure_blood;
      case 'active_fighter':
      default:
        return UserPath.active_fighter;
    }
  }

  @ignore
  bool get isPureBlood => userPath == 'pure_blood';
  @ignore
  bool get isVeteran => userPath == 'veteran';
  @ignore
  bool get isActiveFighter => userPath == 'active_fighter';

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'quitDate': quitDate.toIso8601String(),
      'dailyConsumption': dailyConsumption,
      'packetCost': packetCost,
      'cigarettesInPacket': cigarettesInPacket,
      'yearsSmoked': yearsSmoked,
      'mainMotivation': mainMotivation,
      'criticalCrisisHour': criticalCrisisHour,
      'dreamChestName': dreamChestName,
      'dreamChestCost': dreamChestCost,
      'longestStreakDays': longestStreakDays,
      'highestSavingsPR': highestSavingsPR,
      'totalVolumeSeconds': totalVolumeSeconds,
      'userPath': userPath,
      'userAge': userAge,
    };
  }

  factory UserStats.fromMap(Map<String, dynamic> map) {
    return UserStats()
      ..uid = map['uid'] as String?
      ..quitDate = map['quitDate'] != null ? DateTime.parse(map['quitDate'] as String) : DateTime.now()
      ..dailyConsumption = map['dailyConsumption'] as int? ?? 20
      ..packetCost = (map['packetCost'] as num?)?.toDouble() ?? 60.0
      ..cigarettesInPacket = map['cigarettesInPacket'] as int? ?? 20
      ..yearsSmoked = map['yearsSmoked'] as int? ?? 0
      ..mainMotivation = map['mainMotivation'] as String?
      ..criticalCrisisHour = map['criticalCrisisHour'] as String?
      ..dreamChestName = map['dreamChestName'] as String?
      ..dreamChestCost = (map['dreamChestCost'] as num?)?.toDouble()
      ..longestStreakDays = map['longestStreakDays'] as int? ?? 0
      ..highestSavingsPR = (map['highestSavingsPR'] as num?)?.toDouble() ?? 0.0
      ..totalVolumeSeconds = map['totalVolumeSeconds'] as int? ?? 0
      ..userPath = map['userPath'] as String? ?? 'active_fighter'
      ..userAge = map['userAge'] as int? ?? 0;
  }
}
