import 'package:isar_community/isar.dart';

part 'settings_model.g.dart';

@collection
class SettingsModel {
  Id id = 0; // Tek bir ayar kaydı tutmak için 0 olarak sabitlendi

  String languageCode = 'en';
  String fontFamily = 'Poppins';
  String themeId = 'default';
  bool isDynamicTheme = false;
  DateTime? lastModified;
  DateTime? lastAdWatch;

  SettingsModel({
    this.id = 0,
    this.languageCode = 'en',
    this.fontFamily = 'Poppins',
    this.themeId = 'default',
    this.isDynamicTheme = false,
    this.lastModified,
    this.lastAdWatch,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'languageCode': languageCode,
      'fontFamily': fontFamily,
      'themeId': themeId,
      'isDynamicTheme': isDynamicTheme,
      'lastModified': lastModified?.toIso8601String(),
      'lastAdWatch': lastAdWatch?.toIso8601String(),
    };
  }

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      languageCode: map['languageCode'] ?? 'en',
      fontFamily: map['fontFamily'] ?? 'Poppins',
      themeId: map['themeId'] ?? 'default',
      isDynamicTheme: map['isDynamicTheme'] ?? false,
      lastModified: map['lastModified'] != null ? DateTime.parse(map['lastModified']) : null,
      lastAdWatch: map['lastAdWatch'] != null ? DateTime.parse(map['lastAdWatch']) : null,
    );
  }
}
