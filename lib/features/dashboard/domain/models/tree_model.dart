import 'package:isar/isar.dart';

part 'tree_model.g.dart';

@collection
class TreeModel {
  Id id = 0;

  DateTime quitDate;
  int dailyCigaretteCount;
  double packPrice;
  String treeType;
  int growthCycleDays;
  DateTime? lastModified;

  TreeModel({
    this.id = 0,
    required this.quitDate,
    required this.dailyCigaretteCount,
    required this.packPrice,
    required this.treeType,
    required this.growthCycleDays,
    this.lastModified,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'quitDate': quitDate.toIso8601String(),
      'dailyCigaretteCount': dailyCigaretteCount,
      'packPrice': packPrice,
      'treeType': treeType,
      'growthCycleDays': growthCycleDays,
      'lastModified': lastModified?.toIso8601String(),
    };
  }

  factory TreeModel.fromMap(Map<String, dynamic> map) {
    return TreeModel(
      quitDate: DateTime.parse(map['quitDate']),
      dailyCigaretteCount: map['dailyCigaretteCount'] ?? 20,
      packPrice: (map['packPrice'] ?? 0.0).toDouble(),
      treeType: map['treeType'] ?? 'Cherry Tree',
      growthCycleDays: map['growthCycleDays'] ?? 30,
      lastModified: map['lastModified'] != null ? DateTime.parse(map['lastModified']) : null,
    );
  }
}
