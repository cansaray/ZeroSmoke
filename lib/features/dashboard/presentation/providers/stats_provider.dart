import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/database/isar_service.dart';
import '../../../../core/database/firestore_service.dart';
import '../../../auth/providers/auth_provider.dart';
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
    
    // Immediately update state locally for zero lag (< 10ms)
    state = AsyncData(stats);
    ref.invalidate(quitStatsProvider);

    // Sync with Firestore asynchronously in background without blocking UI
    final User? user = ref.read(currentUserProvider);
    if (user != null) {
      unawaited(() async {
        try {
          final FirestoreService firestore = ref.read(firestoreServiceProvider);
          await firestore.saveUserStats(user.uid, stats).timeout(const Duration(seconds: 5));
        } catch (e) {
          debugPrint("StatsProvider: Background Firestore sync warning: $e");
        }
      }());
    }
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

  bool get isPureBlood => userPath == 'pure_blood';
  bool get isVeteran => userPath == 'veteran';
  bool get isActiveFighter => userPath == 'active_fighter';

  int get days => duration.inDays;
  int get volumeDays => totalVolumeDuration.inDays;
}

@riverpod
Stream<QuitStats> quitStats(QuitStatsRef ref) async* {
  // 1. Safely await the stats. It CAN be null on a fresh install/login.
  final UserStats? stats = await ref.watch(userStatsNotifierProvider.future);

  // 2. If no stats exist yet (new user), yield an empty state and return. 
  // Riverpod will AUTOMATICALLY restart this stream when userStatsNotifierProvider updates.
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

  // 3. If stats exist, handle Shadow Benchmarking for pure_blood path
  if (stats.isPureBlood) {
    final int yearsProtected = (stats.userAge - 18).clamp(0, 100);
    final int protectedDays = yearsProtected * 365;
    final int protectedCigarettes = protectedDays * 20; // 1 pack/day = 20 cigs
    final double protectedMoney = protectedDays * stats.packetCost;
    final double lifeProtected = protectedCigarettes * 11.0;

    while (true) {
      yield QuitStats(
        startDate: DateTime.now().subtract(Duration(days: protectedDays)),
        duration: Duration(days: protectedDays),
        totalVolumeDuration: Duration(days: protectedDays),
        savedMoney: protectedMoney,
        historicalLoss: 0.0,
        notSmokedCount: protectedCigarettes,
        lifeRegainedMinutes: lifeProtected,
        targetProgress: 1.0,
        dreamChestName: stats.dreamChestName,
        dreamChestCost: stats.dreamChestCost,
        cigarettesPerDay: 20,
        pricePerPack: stats.packetCost,
        cigarettesPerPack: 20,
        userPath: stats.userPath,
        userAge: stats.userAge,
      );
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  // 4. Standard precision ticker loop for active_fighter & veteran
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
  // Critical crisis milestones: 3, 7, 21
  return <int>[3, 7, 21].contains(day);
}
