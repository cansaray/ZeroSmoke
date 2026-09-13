import 'package:flutter/material.dart';

class DayCycleTheme extends ThemeExtension<DayCycleTheme> {
  final Color topSkyColor;
  final Color horizonColor;
  final Color ambientColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color accentColor;
  final Color accentText;
  final Color glassCardColor;
  final Color glassBorderColor;
  final Color badgeLabelColor;
  final bool isLightPhase;

  const DayCycleTheme({
    required this.topSkyColor,
    required this.horizonColor,
    required this.ambientColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.accentColor,
    required this.accentText,
    required this.glassCardColor,
    required this.glassBorderColor,
    required this.badgeLabelColor,
    required this.isLightPhase,
  });

  Color get displayAccent => accentColor;

  static const DayCycleTheme dark = DayCycleTheme(
    topSkyColor: Color(0xFF0F1115),
    horizonColor: Color(0xFF0F1115),
    ambientColor: Color(0xFF0F1115),
    textPrimary: Colors.white,
    textSecondary: Colors.white70,
    accentColor: Color(0xFF00E5FF),
    accentText: Color(0xFF00E5FF),
    glassCardColor: Color(0x0CFFFFFF), // ~3% white
    glassBorderColor: Color(0x14FFFFFF), // ~8% white
    badgeLabelColor: Color(0xFF00E5FF),
    isLightPhase: false,
  );

  static const DayCycleTheme night = dark;
  static const DayCycleTheme dawn = dark;
  static const DayCycleTheme sunrise = dark;
  static const DayCycleTheme morning = dark;
  static const DayCycleTheme noon = dark;
  static const DayCycleTheme goldenHour = dark;
  static const DayCycleTheme sunset = dark;
  static const DayCycleTheme blueHour = dark;
  static const DayCycleTheme twilight = dark;

  static DayCycleTheme ofTime({int? hour, int? minute, DateTime? dateTime}) => dark;

  static DayCycleTheme? of(BuildContext context) {
    return Theme.of(context).extension<DayCycleTheme>() ?? dark;
  }

  static DayCycleTheme fallback() => dark;

  @override
  DayCycleTheme copyWith({
    Color? topSkyColor,
    Color? horizonColor,
    Color? ambientColor,
    Color? textPrimary,
    Color? textSecondary,
    Color? accentColor,
    Color? accentText,
    Color? glassCardColor,
    Color? glassBorderColor,
    Color? badgeLabelColor,
    bool? isLightPhase,
  }) {
    return dark;
  }

  @override
  DayCycleTheme lerp(ThemeExtension<DayCycleTheme>? other, double t) {
    return dark;
  }
}
