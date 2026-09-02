import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/health_calculation_service.dart';
import 'dashboard_provider.dart';
import 'stats_provider.dart';
import 'crisis_log_provider.dart';
import '../../domain/models/urge_log.dart';

class WillpowerScoreData {
  final int willpowerScore;
  final double packYears;
  final String exposureCategory;
  final double recoveryFactor;
  final int totalCrisesResisted;
  final double averageResistedIntensity;
  final String resilienceTier;
  final String personalGoalNote;

  const WillpowerScoreData({
    required this.willpowerScore,
    required this.packYears,
    required this.exposureCategory,
    required this.recoveryFactor,
    required this.totalCrisesResisted,
    required this.averageResistedIntensity,
    required this.resilienceTier,
    required this.personalGoalNote,
  });
}

final willpowerScoreProvider = Provider<WillpowerScoreData>((ref) {
  final dashboardState = ref.watch(dashboardNotifierProvider);
  final statsAsync = ref.watch(quitStatsProvider);
  final urgeLogsAsync = ref.watch(crisisLogNotifierProvider);

  final List<UrgeLog> logs = urgeLogsAsync.value ?? <UrgeLog>[];
  final QuitStats? stats = statsAsync.value;

  final Duration quitDuration = stats?.duration ?? Duration.zero;
  final int cleanDays = quitDuration.inDays;
  final int cleanHours = quitDuration.inHours % 24;

  // 1. Pack-Years & Exposure Calculation
  final double packYears = HealthCalculationService.calculatePackYears(
    dailyCigarettes: dashboardState.dailyCigaretteCount,
    yearsSmoked: dashboardState.yearsSmoked,
  );
  final String exposureCategory = HealthCalculationService.getExposureCategory(packYears);
  final double recoveryFactor = HealthCalculationService.getRecoveryFactor(packYears);

  // 2. Crisis Resilience & Score Calculation
  final int totalResisted = logs.length;
  double sumIntensity = 0.0;
  for (final log in logs) {
    sumIntensity += log.intensity;
  }
  final double avgIntensity = totalResisted > 0 ? sumIntensity / totalResisted : 0.0;

  final double baseScore = (cleanDays * 12.0) + (cleanHours * 0.5);
  final double urgeBonus = sumIntensity * 18.0;
  final double resistanceBonus = totalResisted * 25.0;

  final int totalScore = (baseScore + urgeBonus + resistanceBonus).round();

  String tier;
  if (totalScore >= 1000) {
    tier = "Efsanevi Mimar";
  } else if (totalScore >= 500) {
    tier = "Sarsılmaz İrade";
  } else if (totalScore >= 250) {
    tier = "Dirençli Savaşçı";
  } else if (totalScore >= 100) {
    tier = "Kararlı Yolcu";
  } else {
    tier = "Başlangıç Seviyesi";
  }

  return WillpowerScoreData(
    willpowerScore: totalScore,
    packYears: packYears,
    exposureCategory: exposureCategory,
    recoveryFactor: recoveryFactor,
    totalCrisesResisted: totalResisted,
    averageResistedIntensity: avgIntensity,
    resilienceTier: tier,
    personalGoalNote: dashboardState.personalGoal,
  );
});
