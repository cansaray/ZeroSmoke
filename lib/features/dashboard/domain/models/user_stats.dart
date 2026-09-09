import 'package:isar/isar.dart';

part 'user_stats.g.dart';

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
    };
  }

  factory UserStats.fromMap(Map<String, dynamic> map) {
    return UserStats()
      ..uid = map['uid'] as String?
      ..quitDate = DateTime.parse(map['quitDate'] as String)
      ..dailyConsumption = map['dailyConsumption'] as int
      ..packetCost = (map['packetCost'] as num).toDouble()
      ..cigarettesInPacket = map['cigarettesInPacket'] as int
      ..yearsSmoked = map['yearsSmoked'] as int? ?? 0
      ..mainMotivation = map['mainMotivation'] as String?
      ..criticalCrisisHour = map['criticalCrisisHour'] as String?
      ..dreamChestName = map['dreamChestName'] as String?
      ..dreamChestCost = (map['dreamChestCost'] as num?)?.toDouble()
      ..longestStreakDays = map['longestStreakDays'] as int? ?? 0
      ..highestSavingsPR = (map['highestSavingsPR'] as num?)?.toDouble() ?? 0.0
      ..totalVolumeSeconds = map['totalVolumeSeconds'] as int? ?? 0;
  }
}
