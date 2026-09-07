import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/database/isar_service.dart';
import '../../../../core/database/firestore_service.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../spotter/data/spotter_service.dart';
import '../../domain/models/user_stats.dart';

part 'stats_provider.g.dart';

@riverpod
class UserStatsNotifier extends _$UserStatsNotifier {
  @override
  FutureOr<UserStats?> build() async {
    try {
      debugPrint("UserStatsNotifier: Building...");
      final IsarService isar = ref.watch(isarServiceProvider);
      final UserStats? stats = await isar.getUserStats();
      debugPrint("UserStatsNotifier: Stats loaded: ${stats != null}");
      return stats;
    } catch (e, stack) {
      debugPrint("UserStatsNotifier: Error building: $e");
      debugPrint(stack.toString());
      rethrow;
    }
  }

  Future<void> updateStats(UserStats stats) async {
    final IsarService isar = ref.read(isarServiceProvider);
    await isar.saveUserStats(stats);
    
    // Sync with Firestore if possible
    try {
      final User? user = ref.read(currentUserProvider);
      if (user != null) {
        final FirestoreService firestore = ref.read(firestoreServiceProvider);
        await firestore.saveUserStats(user.uid, stats);
        
        // Also update the spotter status if it's a new quit date
        unawaited(ref.read(spotterServiceProvider).updateStatus(
          user.uid,
          lastRelapse: stats.quitDate,
          isCrisis: false,
        ));
      }
    } catch (e) {
      debugPrint("StatsProvider: Firestore sync failed: $e");
    }
    
    state = AsyncData(stats);
  }

  Future<void> reportRelapse() async {
    if (state.value == null) return;
    final UserStats stats = state.value!;
    
    // Calculate current streak duration to add to total volume
    final Duration currentStreakDuration = DateTime.now().difference(stats.quitDate);
    final int additionalSeconds = currentStreakDuration.inSeconds;

    final UserStats updatedStats = UserStats()
      ..id = stats.id
      ..quitDate = DateTime.now() // Reset streak
      ..dailyConsumption = stats.dailyConsumption
      ..packetCost = stats.packetCost
      ..cigarettesInPacket = stats.cigarettesInPacket
      ..dreamChestName = stats.dreamChestName
      ..dreamChestCost = stats.dreamChestCost
      ..longestStreakDays = stats.longestStreakDays
      ..highestSavingsPR = stats.highestSavingsPR
      ..totalVolumeSeconds = stats.totalVolumeSeconds + additionalSeconds;

    await updateStats(updatedStats);
  }

  Future<void> logUrge({int intensity = 5, String? trigger}) async {
    // final isar = ref.read(isarServiceProvider);
    // ... log logic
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
  });

  int get days => duration.inDays;
  int get volumeDays => totalVolumeDuration.inDays;
}

@riverpod
Stream<QuitStats> quitStats(QuitStatsRef ref) async* {
  debugPrint("quitStatsProvider: Starting stream...");
  
  // Use .future to ensure we wait for the first value and propagate errors
  UserStats? stats;
  try {
    stats = await ref.watch(userStatsNotifierProvider.future);
    debugPrint("quitStatsProvider: Stats received: ${stats != null}");
  } catch (e, stack) {
    debugPrint("quitStatsProvider: Error from userStatsNotifierProvider: $e");
    debugPrint(stack.toString());
    rethrow;
  }
  
  if (stats == null) {
    debugPrint("quitStatsProvider: Stats is null, yielding empty stats");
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

  // Historical loss calculation (Static once stats loaded)
  final int totalCigarettesSmokedPast = (stats.yearsSmoked * 365) * stats.dailyConsumption;
  final double totalPacketsSmokedPast = totalCigarettesSmokedPast / stats.cigarettesInPacket;
  final double historicalLossAmount = totalPacketsSmokedPast * stats.packetCost;

  debugPrint("quitStatsProvider: Entering ticker loop");
  while (true) {
    final DateTime now = DateTime.now();
    final Duration diff = now.isAfter(stats.quitDate) ? now.difference(stats.quitDate) : Duration.zero;
    final Duration totalVolume = Duration(seconds: stats.totalVolumeSeconds) + diff;
    
    // Financial calculations
    final double cigarettesPerSecond = stats.dailyConsumption / (24 * 3600);
    final double totalCigarettesNotSmoked = diff.inSeconds * cigarettesPerSecond;
    // final volumeCigarettesNotSmoked = totalVolume.inSeconds * cigarettesPerSecond;
    final double costPerCigarette = stats.packetCost / stats.cigarettesInPacket;
    final double totalSavedMoney = totalCigarettesNotSmoked * costPerCigarette;
    
    // Health calculations (Example: 11 mins per cigarette)
    final double lifeRegained = totalCigarettesNotSmoked * 11.0;

    // Progress to Dream Chest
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
    );
    
    await Future.delayed(const Duration(milliseconds: 100)); // High frequency for ticker
  }
}

@riverpod
bool isCrisisDay(IsCrisisDayRef ref) {
  final QuitStats? stats = ref.watch(quitStatsProvider).value;
  if (stats == null) return false;
  
  final int day = stats.duration.inDays;
  // Critical crisis milestones: 3, 7, 21
  return <int>[3, 7, 21].contains(day);
}
