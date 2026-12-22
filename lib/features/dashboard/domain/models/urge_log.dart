import 'package:isar_community/isar.dart';

part 'urge_log.g.dart';

@collection
class UrgeLog {
  Id id = Isar.autoIncrement;
  
  late DateTime timestamp;
  int intensity = 0; // 1-10
  String? trigger;
  String? notes;
  
  // Environmental & AI Metadata
  String? sentiment; // AI analysis result
  String? weather; // e.g. "Sunny", "Rainy"
  String? location; // e.g. "Home", "Work"
  String? sleepQuality; // e.g. "Poor", "Good"
  
  // Bio-Feedback Sync
  double? hrv; // Heart Rate Variability during crisis
  int? heartRate; // Heart rate during crisis
  
  // AI Forecasting
  double? riskScore; // Calculated risk level at this time
}
