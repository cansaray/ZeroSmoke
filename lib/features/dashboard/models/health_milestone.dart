import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/health_calculation_service.dart';

import '../../../../core/localization/dynamic_translations.dart';

class HealthMilestone {
  final Duration duration;
  final String _title;
  final String _description;
  final String timeText; // Eklendi: "20 dakika", "15 yıl" gibi
  final IconData icon;
  final double? progress;
  final bool? isUnlocked;

  String get title {
    final String activeLang = Intl.defaultLocale ?? 'tr';
    return getLocalizedTitle(activeLang);
  }

  String get description {
    final String activeLang = Intl.defaultLocale ?? 'tr';
    return getLocalizedDescription(activeLang);
  }

  String getLocalizedTitle(String langCode) {
    int idx = defaultMilestones.indexOf(this);
    if (idx != -1) return DynamicTranslations.get(langCode, 'milestone_${idx + 1}_t');
    return _title;
  }

  String getLocalizedDescription(String langCode) {
    int idx = defaultMilestones.indexOf(this);
    if (idx != -1) return DynamicTranslations.get(langCode, 'milestone_${idx + 1}_d');
    return _description;
  }

  String getLocalizedTimeText(String langCode) {
    final parts = timeText.trim().split(' ');
    if (parts.length < 2) return timeText;

    final String numberStr = parts[0];
    final String originalUnit = parts[1].toLowerCase();
    final double? numVal = double.tryParse(numberStr);

    String unitKey = 'unit_minute';
    if (originalUnit.contains('dakika') || originalUnit.contains('min')) {
      unitKey = (numVal != null && numVal != 1) ? 'unit_minute_plural' : 'unit_minute';
    } else if (originalUnit.contains('saat') || originalUnit.contains('hour')) {
      unitKey = (numVal != null && numVal != 1) ? 'unit_hour_plural' : 'unit_hour';
    } else if (originalUnit.contains('gün') || originalUnit.contains('day')) {
      unitKey = (numVal != null && numVal != 1) ? 'unit_day_plural' : 'unit_day';
    } else if (originalUnit.contains('hafta') || originalUnit.contains('week')) {
      unitKey = (numVal != null && numVal != 1) ? 'unit_week_plural' : 'unit_week';
    } else if (originalUnit.contains('ay') || originalUnit.contains('month')) {
      unitKey = (numVal != null && numVal != 1) ? 'unit_month_plural' : 'unit_month';
    } else if (originalUnit.contains('yıl') || originalUnit.contains('year')) {
      unitKey = (numVal != null && numVal != 1) ? 'unit_year_plural' : 'unit_year';
    }

    final String localizedUnit = DynamicTranslations.get(langCode, unitKey);
    return "$numberStr $localizedUnit";
  }

  HealthMilestone({
    required this.duration,
    required String title,
    required String description,
    required this.timeText,
    required this.icon,
    this.progress,
    this.isUnlocked,
  }) : _title = title, _description = description;

  static List<HealthMilestone> get defaultMilestones => milestones;

  Duration get targetDuration => duration;

  HealthMilestone copyWith({
    Duration? duration,
    String? title,
    String? description,
    String? timeText,
    IconData? icon,
    double? progress,
    bool? isUnlocked,
  }) {
    return HealthMilestone(
      duration: duration ?? this.duration,
      title: title ?? this._title,
      description: description ?? this._description,
      timeText: timeText ?? this.timeText,
      icon: icon ?? this.icon,
      progress: progress ?? this.progress,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }

  double getProgress(Duration quitDuration, {double packYears = 0.0}) {
    if (packYears <= 0.0) {
      return (quitDuration.inSeconds / duration.inSeconds).clamp(0.0, 1.0);
    }
    return HealthCalculationService.getAdjustedProgress(
      quitDuration: quitDuration,
      baseMilestoneDuration: duration,
      packYears: packYears,
    );
  }

  bool isAchieved(Duration quitDuration, {double packYears = 0.0}) =>
      getProgress(quitDuration, packYears: packYears) == 1.0;
}

final List<HealthMilestone> milestones = <HealthMilestone>[
  HealthMilestone(
    duration: const Duration(minutes: 20),
    title: "Dolaşım ve Tansiyon Dengesi",
    description: "Kalp atış hızınız ve kan basıncınız normale döner. El ve ayaklar ısınmaya başlar.",
    timeText: "20 Dakika",
    icon: Icons.favorite_outline,
  ),
  HealthMilestone(
    duration: const Duration(hours: 1),
    title: "Kan Dolaşımı",
    description: "Kan dolaşımınız iyileşmeye başlar ve vücut ısınız normale döner.",
    timeText: "1 Saat",
    icon: Icons.timer_outlined,
  ),
  HealthMilestone(
    duration: const Duration(hours: 3),
    title: "Karbonmonoksit Temizliği",
    description: "Kandaki karbonmonoksit seviyesi azalmaya başlar, oksijen taşınımı iyileşir.",
    timeText: "3 Saat",
    icon: Icons.trending_down_rounded,
  ),
  HealthMilestone(
    duration: const Duration(hours: 8),
    title: "Oksijen Seviyesi",
    description: "Kandaki karbonmonoksit seviyesi normale döner, oksijen seviyesi yükselir.",
    timeText: "8 Saat",
    icon: Icons.air_outlined,
  ),
  HealthMilestone(
    duration: const Duration(days: 1),
    title: "Kalp Krizi Riski",
    description: "Kalp krizi geçirme riski azalmaya başlar. Vücudunuz nikotinden tamamen temizlenir.",
    timeText: "24 Saat",
    icon: Icons.favorite_rounded,
  ),
  HealthMilestone(
    duration: const Duration(hours: 48),
    title: "Tat ve Koku Duyusu",
    description: "Sinir uçları onarılmaya başlar. Tat alma ve koku duyularınız keskinleşir.",
    timeText: "48 Saat",
    icon: Icons.restaurant_outlined,
  ),
  HealthMilestone(
    duration: const Duration(hours: 72),
    title: "Solunumun Rahatlaması",
    description: "Bronşiyol tüpler gevşer, nefes almak kolaylaşır ve enerji seviyesi artar.",
    timeText: "72 Saat",
    icon: Icons.flash_on_outlined,
  ),
  HealthMilestone(
    duration: const Duration(days: 7),
    title: "Zihinsel Berraklık",
    description: "Yoksunluk belirtileri azalmaya başlar, zihinsel odaklanma ve enerji artışı görülür.",
    timeText: "1 Hafta",
    icon: Icons.psychology_rounded,
  ),
  HealthMilestone(
    duration: const Duration(days: 14),
    title: "Dolaşım ve Akciğer",
    description: "Dolaşım sistemi iyileşir. Akciğer fonksiyonları %30'a kadar artış gösterir.",
    timeText: "2 Hafta",
    icon: Icons.directions_run_outlined,
  ),
  HealthMilestone(
    duration: const Duration(days: 30),
    title: "Enerji ve Performans Artışı",
    description: "Cildiniz daha sağlıklı görünür. Egzersiz sırasında nefes daralması azalır.",
    timeText: "1 Ay",
    icon: Icons.accessibility_new_outlined,
  ),
  HealthMilestone(
    duration: const Duration(days: 90),
    title: "Akciğer Sağlığı ve Yenilenme",
    description: "Akciğerler temizlenmeye başlar. Enfeksiyon riski belirgin şekilde düşer.",
    timeText: "3 Ay",
    icon: Icons.healing_outlined,
  ),
  HealthMilestone(
    duration: const Duration(days: 180),
    title: "Silia Yenilenmesi",
    description: "Akciğerlerdeki temizleyici tüyler (silia) tamamen iyileşir ve mukusu atar.",
    timeText: "6 Ay",
    icon: Icons.auto_mode_outlined,
  ),
  HealthMilestone(
    duration: const Duration(days: 365),
    title: "Kalp Hastalığı Riski",
    description: "Koroner kalp hastalığı riski, sigara içen birine göre yarı yarıya azalır.",
    timeText: "1 Yıl",
    icon: Icons.favorite_rounded,
  ),
  HealthMilestone(
    duration: const Duration(days: 1095),
    title: "Kalp Krizi Riski",
    description: "Kalp krizi geçirme riskiniz, içmeyen birininkiyle neredeyse eşitlenir.",
    timeText: "3 Yıl",
    icon: Icons.monitor_heart_outlined,
  ),
  HealthMilestone(
    duration: const Duration(days: 1825),
    title: "Felç Riski",
    description: "Felç riski azalır, 5-15 yıl içinde hiç içmemiş birinin seviyesine iner.",
    timeText: "5 Yıl",
    icon: Icons.psychology_outlined,
  ),
  HealthMilestone(
    duration: const Duration(days: 2920),
    title: "Gırtlak ve Yemek Borusu",
    description: "Gırtlak ve yemek borusu kanseri riski yarı yarıya azalır.",
    timeText: "8 Yıl",
    icon: Icons.shield_outlined,
  ),
  HealthMilestone(
    duration: const Duration(days: 3650),
    title: "Akciğer Kanseri Riski",
    description: "Akciğer kanseri ölüm riski yarıya iner. Ağız ve boğaz kanseri riski azalır.",
    timeText: "10 Yıl",
    icon: Icons.health_and_safety_outlined,
  ),
  HealthMilestone(
    duration: const Duration(days: 5475),
    title: "Tam İyileşme",
    description: "Koroner kalp hastalığı riski, hiç sigara içmemiş bir kişinin seviyesine iner.",
    timeText: "15 Yıl",
    icon: Icons.verified_user_outlined,
  ),
];
