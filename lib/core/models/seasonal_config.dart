import 'package:flutter/material.dart';

class SeasonalConfig {
  final String themeName;
  final String? backgroundImageUrl;
  final Color? primaryColor;
  final bool isSpecialEvent;

  SeasonalConfig({
    required this.themeName,
    this.backgroundImageUrl,
    this.primaryColor,
    this.isSpecialEvent = false,
  });

  factory SeasonalConfig.fromJson(Map<String, dynamic> json) {
    return SeasonalConfig(
      themeName: json['theme_name'] ?? 'default',
      backgroundImageUrl: json['background_image_url'],
      primaryColor: json['primary_color'] != null 
          ? Color(int.parse(json['primary_color'].replaceFirst('#', '0xff'))) 
          : null,
      isSpecialEvent: json['is_special_event'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'theme_name': themeName,
      'background_image_url': backgroundImageUrl,
      'primary_color': primaryColor?.toARGB32().toRadixString(16).padLeft(8, '0'),
      'is_special_event': isSpecialEvent,
    };
  }

  @override
  String toString() {
    return 'SeasonalConfig(themeName: $themeName, isSpecialEvent: $isSpecialEvent)';
  }
}
