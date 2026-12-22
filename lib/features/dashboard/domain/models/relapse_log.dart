import 'package:isar_community/isar.dart';

part 'relapse_log.g.dart';

@collection
class RelapseLog {
  Id id = Isar.autoIncrement;
  
  late DateTime timestamp;
  String? trigger; // "Stress", "Social", "Alcohol", etc.
  String? feelings;
  String? notes;
}
