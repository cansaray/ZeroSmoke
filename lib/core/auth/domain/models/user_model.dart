import 'package:isar/isar.dart';

part 'user_model.g.dart';

@collection
class UserModel {
  Id id = 0; // Local ID, usually 0 for single user

  String? uid; // Firebase UID
  int streakDays = 0;
  int totalVolumeDays = 0; // Cumulative clean days (XP system)
  bool isPremium = false;
  List<String> unlockedTrees = <String>['Cherry Tree'];
  DateTime? lastModified;

  UserModel({
    this.uid,
    this.streakDays = 0,
    this.totalVolumeDays = 0,
    this.isPremium = false,
    this.unlockedTrees = const <String>['Cherry Tree'],
    this.lastModified,
  });

  UserModel copyWith({
    Id? id,
    String? uid,
    int? streakDays,
    int? totalVolumeDays,
    bool? isPremium,
    List<String>? unlockedTrees,
    DateTime? lastModified,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      streakDays: streakDays ?? this.streakDays,
      totalVolumeDays: totalVolumeDays ?? this.totalVolumeDays,
      isPremium: isPremium ?? this.isPremium,
      unlockedTrees: unlockedTrees ?? this.unlockedTrees,
      lastModified: lastModified ?? this.lastModified,
    )..id = id ?? this.id;
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'streakDays': streakDays,
      'totalVolumeDays': totalVolumeDays,
      'isPremium': isPremium,
      'unlockedTrees': unlockedTrees,
      'lastModified': lastModified?.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'],
      streakDays: map['streakDays'] ?? 0,
      totalVolumeDays: map['totalVolumeDays'] ?? 0,
      isPremium: map['isPremium'] ?? false,
      unlockedTrees: List<String>.from(map['unlockedTrees'] ?? <dynamic>['Cherry Tree']),
      lastModified: map['lastModified'] != null ? DateTime.parse(map['lastModified']) : null,
    );
  }
}
