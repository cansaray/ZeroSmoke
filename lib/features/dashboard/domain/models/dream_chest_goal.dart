import 'package:isar_community/isar.dart';

part 'dream_chest_goal.g.dart';

@collection
class DreamChestGoal {
  Id id = Isar.autoIncrement;

  String? title;
  double targetAmount = 0.0;
  String? iconPath;
  DateTime? createdAt;

  DreamChestGoal({
    this.title,
    this.targetAmount = 0.0,
    this.iconPath,
    this.createdAt,
  });
}
