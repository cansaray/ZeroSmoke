import 'package:intl/intl.dart';
import '../../../core/localization/dynamic_translations.dart';
import '../presentation/providers/mood_history_provider.dart';

/// Immutable model representing calculated health and financial metrics
/// based on onboarding inputs and elapsed smoke-free time.
class AnalyticsData {
  final double cigarettesNotSmoked;
  final double moneySaved;
  final double lifeGainedMinutes;
  final double reclaimedFreeTimeMinutes;
  final double tarAvoidedMg;
  final double historicalExpenditure;
  final Duration elapsedTime;
  final int yearsSmoked;
  final double packsPerDay;
  final int cigarettesPerPack;
  final double packPrice;

  const AnalyticsData({
    required this.cigarettesNotSmoked,
    required this.moneySaved,
    required this.lifeGainedMinutes,
    required this.reclaimedFreeTimeMinutes,
    required this.tarAvoidedMg,
    required this.historicalExpenditure,
    required this.elapsedTime,
    required this.yearsSmoked,
    required this.packsPerDay,
    required this.cigarettesPerPack,
    required this.packPrice,
  });

  /// Formats Life Gained to "+X Saat" or "+X Gün" format dynamically.
  String get formattedLifeGained {
    final String activeLocale = Intl.defaultLocale ?? 'tr';
    final double hours = lifeGainedMinutes / 60.0;
    if (hours < 24.0) {
      final String unit = DynamicTranslations.get('unit_hour', activeLocale);
      return "+${hours.toStringAsFixed(1)} $unit";
    } else {
      final double days = hours / 24.0;
      final String unit = DynamicTranslations.get('unit_day', activeLocale);
      return "+${days.toStringAsFixed(1)} $unit";
    }
  }

  /// Formats Money Saved with currency symbol on the right.
  String get formattedMoneySaved {
    final String activeLocale = Intl.defaultLocale ?? 'tr';
    final NumberFormat formatter = NumberFormat.currency(
      symbol: '',
      decimalDigits: 2,
      locale: activeLocale,
    );
    return "${formatter.format(moneySaved).trim()} ₺";
  }

  /// Formats Free Time Gained to "+X Saat".
  String get formattedFreeTimeGained {
    final String activeLocale = Intl.defaultLocale ?? 'tr';
    final String unit = DynamicTranslations.get('unit_hour', activeLocale);
    final double hours = reclaimedFreeTimeMinutes / 60.0;
    return "+${hours.toStringAsFixed(1)} $unit";
  }

  /// Formats Tar Avoided as ~X mg or ~X g.
  String get formattedTarAvoided {
    if (tarAvoidedMg >= 1000.0) {
      final double grams = tarAvoidedMg / 1000.0;
      return "~${grams.toStringAsFixed(1)} g";
    } else {
      return "~${tarAvoidedMg.toStringAsFixed(0)} mg";
    }
  }

  /// Formats Historical Expenditure with currency symbol on the right.
  String get formattedHistoricalExpenditure {
    final String activeLocale = Intl.defaultLocale ?? 'tr';
    final NumberFormat formatter = NumberFormat.currency(
      symbol: '',
      decimalDigits: 0,
      locale: activeLocale,
    );
    return "${formatter.format(historicalExpenditure).trim()} ₺";
  }

  /// Opportunity cost calculated with estimated compound growth rate over years smoked
  /// (compounding at ~12% nominal annual yield / gold growth rate).
  double get opportunityCost {
    if (yearsSmoked <= 0) return historicalExpenditure;
    double compoundMultiplier = 1.0;
    for (int i = 0; i < yearsSmoked; i++) {
      compoundMultiplier *= 1.12;
    }
    return historicalExpenditure * compoundMultiplier;
  }

  /// Formats Opportunity Cost with currency symbol on the right.
  String get formattedOpportunityCost {
    final String activeLocale = Intl.defaultLocale ?? 'tr';
    final NumberFormat formatter = NumberFormat.currency(
      symbol: '',
      decimalDigits: 0,
      locale: activeLocale,
    );
    return "${formatter.format(opportunityCost).trim()} ₺";
  }

  /// Daily smoking cost based on onboarding packs per day and pack price.
  double get dailyCost => packsPerDay * packPrice;

  /// Future savings projections
  double get futureSavings30Days => dailyCost * 30.0;
  double get futureSavings6Months => dailyCost * 182.5;
  double get futureSavings1Year => dailyCost * 365.0;

  String get formattedFutureSavings30Days => _formatAmount(futureSavings30Days);
  String get formattedFutureSavings6Months => _formatAmount(futureSavings6Months);
  String get formattedFutureSavings1Year => _formatAmount(futureSavings1Year);

  static String _formatAmount(double amount) {
    final String activeLocale = Intl.defaultLocale ?? 'tr';
    final NumberFormat formatter = NumberFormat.currency(
      symbol: '',
      decimalDigits: 0,
      locale: activeLocale,
    );
    return "${formatter.format(amount).trim()} ₺";
  }
}

class MoodChartBarData {
  final String dayName;
  final String emoji;
  final double heightFactor;
  final DateTime timestamp;

  const MoodChartBarData({
    required this.dayName,
    required this.emoji,
    required this.heightFactor,
    required this.timestamp,
  });
}

/// Mathematical Health Model Calculation Engine
class AnalyticsCalculationEngine {
  /// Calculates all analytics metrics based on user onboarding parameters.
  static AnalyticsData calculate({
    required DateTime quitDate,
    required int yearsSmoked,
    required double packsPerDay,
    required int cigarettesPerPack,
    required double packPrice,
    DateTime? now,
  }) {
    final DateTime current = now ?? DateTime.now();
    final Duration elapsedTime = current.isAfter(quitDate) ? current.difference(quitDate) : Duration.zero;

    final int safeCigarettesPerPack = cigarettesPerPack > 0 ? cigarettesPerPack : 20;
    final double safePacksPerDay = packsPerDay >= 0 ? packsPerDay : 0.0;
    final int safeYearsSmoked = yearsSmoked >= 0 ? yearsSmoked : 0;
    final double safePackPrice = packPrice >= 0 ? packPrice : 0.0;

    // Elapsed Time in hours
    final double elapsedHours = elapsedTime.inMilliseconds / (1000.0 * 3600.0);

    // Cigarettes Not Smoked = (Elapsed Time / 24 Hours) * (Packs Per Day * Cigarettes Per Pack)
    final double cigarettesPerDay = safePacksPerDay * safeCigarettesPerPack;
    final double cigarettesNotSmoked = (elapsedHours / 24.0) * cigarettesPerDay;

    // Money Saved = (Cigarettes Not Smoked / Cigarettes Per Pack) * Pack Price
    final double moneySaved = (cigarettesNotSmoked / safeCigarettesPerPack) * safePackPrice;

    // Life Gained = Cigarettes Not Smoked * 11 Minutes
    final double lifeGainedMinutes = cigarettesNotSmoked * 11.0;

    // Reclaimed Free Time = Cigarettes Not Smoked * 6 Minutes
    final double reclaimedFreeTimeMinutes = cigarettesNotSmoked * 6.0;

    // Tar Avoided = Cigarettes Not Smoked * 10 mg
    final double tarAvoidedMg = cigarettesNotSmoked * 10.0;

    // Historical Expenditure = Years Smoked * 365 * Packs Per Day * Current Pack Price
    final double historicalExpenditure = safeYearsSmoked * 365.0 * safePacksPerDay * safePackPrice;

    return AnalyticsData(
      cigarettesNotSmoked: cigarettesNotSmoked,
      moneySaved: moneySaved,
      lifeGainedMinutes: lifeGainedMinutes,
      reclaimedFreeTimeMinutes: reclaimedFreeTimeMinutes,
      tarAvoidedMg: tarAvoidedMg,
      historicalExpenditure: historicalExpenditure,
      elapsedTime: elapsedTime,
      yearsSmoked: safeYearsSmoked,
      packsPerDay: safePacksPerDay,
      cigarettesPerPack: safeCigarettesPerPack,
      packPrice: safePackPrice,
    );
  }

  /// Processes recent mood entries into domain chart data for the mood trend visualizer.
  static List<MoodChartBarData> processRecentMoodHistory(
    List<MoodEntry> history, {
    String? locale,
  }) {
    final String activeLocale = locale ?? Intl.defaultLocale ?? 'tr';
    final List<MoodEntry> recent7 = history.length > 7
        ? history.sublist(history.length - 7)
        : history;

    return recent7.map((entry) {
      final String dayName = DateFormat('E', activeLocale).format(entry.timestamp).toUpperCase();
      final double barHeightFactor = (entry.level / 4.0).clamp(0.2, 1.0);
      return MoodChartBarData(
        dayName: dayName,
        emoji: entry.emoji,
        heightFactor: barHeightFactor,
        timestamp: entry.timestamp,
      );
    }).toList();
  }
}
