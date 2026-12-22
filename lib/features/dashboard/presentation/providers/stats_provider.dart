import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/models/user_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../models/health_milestone.dart';

part 'stats_provider.g.dart';

@riverpod
class UserStatsNotifier extends _$UserStatsNotifier {
  @override
  FutureOr<UserStats?> build() async {
    try {
      debugPrint("UserStatsNotifier: Building...");
      final DashboardRepository repo = ref.watch(dashboardRepositoryProvider);
      final UserStats? stats = await repo.getUserStats();
      debugPrint("UserStatsNotifier: Stats loaded: ${stats != null}");
      return stats;
    } catch (e, stack) {
      debugPrint("UserStatsNotifier: Error building: $e");
      debugPrint(stack.toString());
      rethrow;
    }
  }

  Future<void> updateStats(UserStats stats) async {
    final DashboardRepository repo = ref.read(dashboardRepositoryProvider);
    await repo.saveUserStats(stats);

    // Immediately update state locally for zero lag (< 10ms)
    state = AsyncData<UserStats?>(stats);
    ref.invalidate(quitStatsProvider);
  }

  Future<void> setActiveDreamChestGoal(String name, double cost) async {
    final DashboardRepository repo = ref.read(dashboardRepositoryProvider);
    final UserStats stats = await repo.getUserStats() ?? UserStats();
    stats.dreamChestName = name;
    stats.dreamChestCost = cost;
    await updateStats(stats);
  }

  Future<void> reportRelapse() async {
    if (state.value == null) return;
    final UserStats stats = state.value!;

    // Calculate current streak duration to add to total volume
    final Duration currentStreakDuration = DateTime.now().difference(stats.quitDate);
    final int additionalSeconds = currentStreakDuration.inSeconds.clamp(0, 1 << 31);

    final UserStats updatedStats = UserStats()
      ..id = stats.id
      ..uid = stats.uid
      ..quitDate = DateTime.now() // Reset streak
      ..dailyConsumption = stats.dailyConsumption
      ..packetCost = stats.packetCost
      ..cigarettesInPacket = stats.cigarettesInPacket
      ..yearsSmoked = stats.yearsSmoked
      ..mainMotivation = stats.mainMotivation
      ..criticalCrisisHour = stats.criticalCrisisHour
      ..dreamChestName = stats.dreamChestName
      ..dreamChestCost = stats.dreamChestCost
      ..longestStreakDays = stats.longestStreakDays
      ..highestSavingsPR = stats.highestSavingsPR
      ..totalVolumeSeconds = stats.totalVolumeSeconds + additionalSeconds
      ..userPath = stats.userPath
      ..userAge = stats.userAge;

    await updateStats(updatedStats);
  }

  Future<void> logUrge({int intensity = 5, String? trigger}) async {
    // Local log logic
  }
}

class QuitStats {
  final DateTime startDate;
  final Duration duration;
  final Duration totalVolumeDuration;
  final double savedMoney;
  final double historicalLoss;
  final int notSmokedCount;
  final double lifeRegainedMinutes;
  final double targetProgress;
  final String? dreamChestName;
  final double? dreamChestCost;
  final int cigarettesPerDay;
  final double pricePerPack;
  final int cigarettesPerPack;
  final String userPath;
  final int userAge;

  QuitStats({
    required this.startDate,
    required this.duration,
    required this.totalVolumeDuration,
    required this.savedMoney,
    required this.historicalLoss,
    required this.notSmokedCount,
    required this.lifeRegainedMinutes,
    required this.targetProgress,
    this.dreamChestName,
    this.dreamChestCost,
    this.cigarettesPerDay = 20,
    this.pricePerPack = 0.0,
    this.cigarettesPerPack = 20,
    this.userPath = 'active_fighter',
    this.userAge = 0,
  });

  bool get isPureBlood => false;
  bool get isVeteran => false;
  bool get isActiveFighter => true;

  int get days => duration.inDays;
  int get volumeDays => totalVolumeDuration.inDays;

  double get healthRecoveryProgress {
    final milestones = HealthMilestone.defaultMilestones;
    if (milestones.isEmpty) return 0.0;
    double sum = 0.0;
    for (final m in milestones) {
      sum += m.getProgress(duration);
    }
    return (sum / milestones.length).clamp(0.0, 1.0);
  }
}

@riverpod
Stream<QuitStats> quitStats(QuitStatsRef ref) async* {
  // 1. Safely await the stats. It CAN be null on a fresh install.
  final UserStats? stats = await ref.watch(userStatsNotifierProvider.future);

  // 2. If no stats exist yet (new user), yield an empty state and return.
  if (stats == null) {
    yield QuitStats(
      startDate: DateTime.now(),
      duration: Duration.zero,
      totalVolumeDuration: Duration.zero,
      savedMoney: 0,
      historicalLoss: 0,
      notSmokedCount: 0,
      lifeRegainedMinutes: 0,
      targetProgress: 0,
    );
    return; 
  }

  // 3. Standard precision ticker loop for local tracking
  final int totalCigarettesSmokedPast = (stats.yearsSmoked * 365) * stats.dailyConsumption;
  final double totalPacketsSmokedPast = totalCigarettesSmokedPast / stats.cigarettesInPacket;
  final double historicalLossAmount = totalPacketsSmokedPast * stats.packetCost;

  while (true) {
    final DateTime now = DateTime.now();
    final Duration diff = now.isAfter(stats.quitDate) ? now.difference(stats.quitDate) : Duration.zero;
    final Duration totalVolume = Duration(seconds: stats.totalVolumeSeconds) + diff;

    final double cigarettesPerSecond = stats.dailyConsumption / (24 * 3600);
    final double totalCigarettesNotSmoked = diff.inSeconds * cigarettesPerSecond;
    final double costPerCigarette = stats.packetCost / stats.cigarettesInPacket;
    final double totalSavedMoney = totalCigarettesNotSmoked * costPerCigarette;

    final double lifeRegained = totalCigarettesNotSmoked * 11.0;
    
    double progress = 0.0;
    if (stats.dreamChestCost != null && stats.dreamChestCost! > 0) {
      progress = (totalSavedMoney / stats.dreamChestCost!).clamp(0.0, 1.0).toDouble();
    }

    yield QuitStats(
      startDate: stats.quitDate,
      duration: diff,
      totalVolumeDuration: totalVolume,
      savedMoney: totalSavedMoney.toDouble(),
      historicalLoss: historicalLossAmount.toDouble(),
      notSmokedCount: totalCigarettesNotSmoked.toInt(),
      lifeRegainedMinutes: lifeRegained.toDouble(),
      targetProgress: progress.toDouble(),
      dreamChestName: stats.dreamChestName,
      dreamChestCost: stats.dreamChestCost,
      cigarettesPerDay: stats.dailyConsumption,
      pricePerPack: stats.packetCost,
      cigarettesPerPack: stats.cigarettesInPacket,
      userPath: stats.userPath,
      userAge: stats.userAge,
    );
    await Future.delayed(const Duration(milliseconds: 1000)); 
  }
}

@riverpod
bool isCrisisDay(IsCrisisDayRef ref) {
  final QuitStats? stats = ref.watch(quitStatsProvider).value;
  if (stats == null) return false;
  
  final int day = stats.duration.inDays;
  return <int>[3, 7, 21].contains(day);
}
