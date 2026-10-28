import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Zero Smoke Gamification Rank Tier Model
/// Sigarasız geçirilen süreye göre kullanıcının rütbesini, seviyesini ve renk paletini belirler.
import '../../../../core/localization/dynamic_translations.dart';

class GamificationRank {
  final String _title;
  final String _phaseName;
  final Color primaryColor;
  final Color secondaryColor;
  final IconData icon;
  final int level;

  String get title {
    final String activeLang = Intl.defaultLocale ?? 'tr';
    return getLocalizedTitle(activeLang);
  }

  String get phaseName {
    final String activeLang = Intl.defaultLocale ?? 'tr';
    return getLocalizedPhaseName(activeLang);
  }

  String getLocalizedTitle(String langCode) {
    return DynamicTranslations.get(langCode, 'rank_${level}_t');
  }

  String getLocalizedPhaseName(String langCode) {
    return DynamicTranslations.get(langCode, 'rank_${level}_p');
  }

  const GamificationRank({
    required String title,
    required String phaseName,
    required this.primaryColor,
    required this.secondaryColor,
    required this.icon,
    required this.level,
  }) : _title = title, _phaseName = phaseName;

  static const GamificationRank defaultRank = GamificationRank(
    title: "BAŞLANGIÇ",
    phaseName: "DETOX",
    primaryColor: Color(0xFF38BDF8),
    secondaryColor: Color(0xFF10B981),
    icon: Icons.electric_bolt_rounded,
    level: 1,
  );

  /// Sigarasız geçirilen süreye göre rütbe nesnesini döndürür.
  static GamificationRank fromDuration(Duration? duration) {
    if (duration == null || duration.isNegative) {
      return defaultRank;
    }
    final int days = duration.inDays;

    if (days >= 730) {
      return const GamificationRank(
        title: "ÖZGÜR RUH",
        phaseName: "FREE SPIRIT",
        primaryColor: Color(0xFF8B5CF6),
        secondaryColor: Color(0xFF6D28D9),
        icon: Icons.all_inclusive_rounded,
        level: 11,
      );
    } else if (days >= 365) {
      return const GamificationRank(
        title: "ÇELİK İRADE",
        phaseName: "STEEL WILL",
        primaryColor: Color(0xFFEF4444),
        secondaryColor: Color(0xFFB91C1C),
        icon: Icons.local_fire_department_rounded,
        level: 10,
      );
    } else if (days >= 270) {
      return const GamificationRank(
        title: "KORUYUCU",
        phaseName: "PROTECTOR",
        primaryColor: Color(0xFFF59E0B),
        secondaryColor: Color(0xFFD97706),
        icon: Icons.shield_moon_rounded,
        level: 9,
      );
    } else if (days >= 180) {
      return const GamificationRank(
        title: "SAF NEFES",
        phaseName: "PURE BREATH",
        primaryColor: Color(0xFFE2E8F0),
        secondaryColor: Color(0xFF94A3B8),
        icon: Icons.diamond_rounded,
        level: 8,
      );
    } else if (days >= 90) {
      return const GamificationRank(
        title: "EGEMENLİK",
        phaseName: "SOVEREIGNTY",
        primaryColor: Color(0xFF6366F1),
        secondaryColor: Color(0xFF4338CA),
        icon: Icons.workspace_premium_rounded,
        level: 7,
      );
    } else if (days >= 30) {
      return const GamificationRank(
        title: "YÜKSELİŞ",
        phaseName: "ASCENSION",
        primaryColor: Color(0xFF3B82F6),
        secondaryColor: Color(0xFF1D4ED8),
        icon: Icons.military_tech_rounded,
        level: 6,
      );
    } else if (days >= 14) {
      return const GamificationRank(
        title: "DİRİLİŞ",
        phaseName: "RESURRECTION",
        primaryColor: Color(0xFF10B981),
        secondaryColor: Color(0xFF047857),
        icon: Icons.eco_rounded,
        level: 5,
      );
    } else if (days >= 7) {
      return const GamificationRank(
        title: "SAVAŞÇI",
        phaseName: "WARRIOR",
        primaryColor: Color(0xFF14B8A6),
        secondaryColor: Color(0xFF0F766E),
        icon: Icons.shield_rounded,
        level: 4,
      );
    } else if (days >= 3) {
      return const GamificationRank(
        title: "ARINMA",
        phaseName: "PURIFICATION",
        primaryColor: Color(0xFF06B6D4),
        secondaryColor: Color(0xFF0369A1),
        icon: Icons.water_drop_rounded,
        level: 3,
      );
    } else if (days >= 1) {
      return const GamificationRank(
        title: "DİRENİŞ",
        phaseName: "RESISTANCE",
        primaryColor: Color(0xFF38BDF8),
        secondaryColor: Color(0xFF0284C7),
        icon: Icons.bolt_rounded,
        level: 2,
      );
    } else {
      return const GamificationRank(
        title: "BAŞLANGIÇ",
        phaseName: "İLK ADIM",
        primaryColor: Color(0xFF38BDF8),
        secondaryColor: Color(0xFF0EA5E9),
        icon: Icons.electric_bolt_rounded,
        level: 1,
      );
    }
  }
}
