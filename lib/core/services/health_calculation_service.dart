import 'dart:math';

/// Service providing advanced health algorithms:
/// - Pack-Years & Chronic Exposure Engine
/// - Personalized Biological Recovery Multipliers
class HealthCalculationService {
  /// Calculates Pack-Years exposure score.
  /// Formula: (dailyCigarettes / 20) * yearsSmoked
  static double calculatePackYears({
    required int dailyCigarettes,
    required int yearsSmoked,
  }) {
    if (dailyCigarettes <= 0 || yearsSmoked <= 0) return 0.0;
    final double packsPerDay = dailyCigarettes / 20.0;
    return (packsPerDay * yearsSmoked).clamp(0.0, 100.0);
  }

  /// Categorizes chronic exposure level based on Pack-Years.
  static String getExposureCategory(double packYears) {
    if (packYears <= 0) return "Minimum Risk";
    if (packYears < 3.0) return "Hafif Maruziyet";
    if (packYears < 10.0) return "Orta Maruziyet";
    if (packYears < 25.0) return "Yüksek Maruziyet";
    return "Ciddi Kronik Maruziyet";
  }

  /// Calculates personalized biological recovery factor.
  /// Multiplier scales the base timeline required for cellular and organ recovery.
  static double getRecoveryFactor(double packYears) {
    if (packYears <= 2.0) return 1.0;
    if (packYears <= 10.0) {
      return 1.0 + (packYears - 2.0) * 0.02; // 1.0x to 1.16x
    }
    if (packYears <= 25.0) {
      return 1.16 + (packYears - 10.0) * 0.015; // 1.16x to 1.385x
    }
    return 1.385 + min((packYears - 25.0) * 0.01, 0.4); // max ~1.78x
  }

  /// Calculates adjusted progress (0.0 to 1.0) for a health milestone.
  static double getAdjustedProgress({
    required Duration quitDuration,
    required Duration baseMilestoneDuration,
    required double packYears,
  }) {
    if (baseMilestoneDuration.inSeconds <= 0) return 1.0;
    final double factor = getRecoveryFactor(packYears);
    final double adjustedTotalSeconds = baseMilestoneDuration.inSeconds * factor;
    return (quitDuration.inSeconds / adjustedTotalSeconds).clamp(0.0, 1.0);
  }
}
