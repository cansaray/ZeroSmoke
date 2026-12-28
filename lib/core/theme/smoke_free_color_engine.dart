import 'package:flutter/material.dart';
import '../services/new_year_2027_service.dart';

/// Helper engine to compute the dynamic theme/timer color based on smoke-free duration.
class SmokeFreeColorEngine {
  SmokeFreeColorEngine._();

  /// Calculates the dynamic timer color based on the smoke-free duration.
  /// During the New Year 2027 window (Dec 31 – Jan 2), returns Midnight Gold
  /// across Splash, Onboarding, Dashboard, and Bottom Bar for a cohesive festive theme.
  static Color getColorForDuration(Duration duration) {
    if (NewYear2027Service.isNewYearWindow()) {
      return NewYear2027Service.champagneGold;
    }
    final int minutes = duration.inMinutes;
    final int hours = duration.inHours;
    final int days = duration.inDays;

    if (minutes < 20) {
      // 0 - 20 minutes: Flame Red
      return const Color(0xFFEF4444);
    } else if (hours < 1) {
      // 20 min - 1 hour: Crimson Orange
      return const Color(0xFFF97316);
    } else if (hours < 3) {
      // 1 hour - 3 hours: Amber Gold
      return const Color(0xFFF59E0B);
    } else if (hours < 8) {
      // 3 hours - 8 hours: Electric Gold
      return const Color(0xFFEAB308);
    } else if (hours < 24) {
      // 8 hours - 24 hours (1 day): Lime Green
      return const Color(0xFF84CC16);
    } else if (days < 2) {
      // 24 hours - 48 hours (2 days): Emerald Green
      return const Color(0xFF10B981);
    } else if (days < 3) {
      // 48 hours - 72 hours (3 days): Aqua Turquoise
      return const Color(0xFF06B6D4);
    } else if (days < 7) {
      // 72 hours - 1 week (7 days): Sky Blue
      return const Color(0xFF0EA5E9);
    } else if (days < 14) {
      // 1 week - 2 weeks: Vibrant Cyan Blue
      return const Color(0xFF38BDF8);
    } else if (days < 30) {
      // 2 weeks - 1 month: Indigo
      return const Color(0xFF6366F1);
    } else if (days < 90) {
      // 1 month - 3 months: Deep Purple
      return const Color(0xFF8B5CF6);
    } else if (days < 180) {
      // 3 months - 6 months: Orchid Violet
      return const Color(0xFFA855F7);
    } else if (days < 365) {
      // 6 months - 1 year: Magenta Pink
      return const Color(0xFFEC4899);
    } else {
      // 1 year and beyond: Annual distinct colors up to 15 years
      final int years = days ~/ 365;
      switch (years) {
        case 1:
          return const Color(0xFFF43F5E); // Ruby Rose
        case 2:
          return const Color(0xFF10B981); // Master Emerald
        case 3:
          return const Color(0xFF06B6D4); // Diamond Turquoise
        case 4:
          return const Color(0xFF3B82F6); // Sapphire Blue
        case 5:
          return const Color(0xFF6366F1); // Cosmic Indigo
        case 6:
          return const Color(0xFF8B5CF6); // Royal Violet
        case 7:
          return const Color(0xFFD946EF); // Neon Fuchsia
        case 8:
          return const Color(0xFFEC4899); // Hot Pink
        case 9:
          return const Color(0xFFF43F5E); // Plasma Crimson
        case 10:
          return const Color(0xFFEAB308); // Imperial Gold
        case 11:
          return const Color(0xFF84CC16); // Jade Lime
        case 12:
          return const Color(0xFF00F5D4); // Cyber Mint
        case 13:
          return const Color(0xFF00BBF9); // Electric Cyan
        case 14:
          return const Color(0xFF7B2CBF); // Galactic Amethyst
        default:
          return const Color(0xFFFF007F); // Ultimate Titanium Rose
      }
    }
  }

  /// Calculates the dynamic timer color based on a quit DateTime.
  static Color getColorFromQuitDate(DateTime? quitDate) {
    if (NewYear2027Service.isNewYearWindow()) {
      return NewYear2027Service.champagneGold;
    }
    if (quitDate == null) {
      return const Color(0xFFEF4444); // Default early stage
    }
    final Duration duration = DateTime.now().difference(quitDate);
    if (duration.isNegative) {
      return const Color(0xFFEF4444);
    }
    return getColorForDuration(duration);
  }

  /// Returns a WCAG-accessible foreground text/icon color for any stage accent color.
  static Color contrastOn(Color background) {
    return ThemeData.estimateBrightnessForColor(background) == Brightness.light
        ? const Color(0xFF0A1428)
        : Colors.white;
  }

  /// Returns a localized stage label matching the dynamic color level for a duration.
  static String getStageLabel(Duration duration, {bool isTurkish = true}) {
    final int minutes = duration.inMinutes;
    final int hours = duration.inHours;
    final int days = duration.inDays;

    if (minutes < 20) return isTurkish ? 'İlk Kıvılcım' : 'First Spark';
    if (hours < 1) return isTurkish ? 'Detoks Başlangıcı' : 'Detox Start';
    if (hours < 3) return isTurkish ? 'İlk Denge' : 'First Balance';
    if (hours < 8) return isTurkish ? 'Oksijen Yükselişi' : 'Oxygen Rise';
    if (hours < 24) return isTurkish ? 'İlk 24 Saat' : 'First 24 Hours';
    if (days < 2) return isTurkish ? 'Zümrüt Adım' : 'Emerald Step';
    if (days < 3) return isTurkish ? 'Temiz Nefes' : 'Clean Breath';
    if (days < 7) return isTurkish ? 'İlk Hafta' : 'First Week';
    if (days < 14) return isTurkish ? 'Güçlü Ritim' : 'Strong Rhythm';
    if (days < 30) return isTurkish ? 'Çelik İrade' : 'Steel Will';
    if (days < 90) return isTurkish ? 'Özgür Yaşam' : 'Free Life';
    if (days < 180) return isTurkish ? 'Usta Seviye' : 'Master Level';
    if (days < 365) return isTurkish ? 'Efsanevi Yol' : 'Legendary Path';
    return isTurkish ? 'Şampiyon' : 'Champion';
  }
}
