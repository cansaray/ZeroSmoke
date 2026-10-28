import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/models/dream_chest_goal.dart';
import '../../domain/models/user_stats.dart';
import '../../domain/models/urge_log.dart';
import '../../domain/models/relapse_log.dart';
import '../../../../core/database/isar_service.dart';

part 'dashboard_provider.g.dart';

class DashboardState {
  final DateTime quitDate;
  final int dailyCigaretteCount;
  final int cigarettesPerPack;
  final double packPrice;
  final int minutesPerCigarette;
  final int yearsSmoked;
  final String personalGoal;
  final List<DreamChestGoal> savingsGoals;
  
  DashboardState({
    required this.quitDate,
    this.dailyCigaretteCount = 20,
    this.cigarettesPerPack = 20,
    this.packPrice = 130.0,
    this.minutesPerCigarette = 5,
    this.yearsSmoked = 5,
    this.personalGoal = '',
    this.savingsGoals = const <DreamChestGoal>[],
  });

  DashboardState copyWith({
    DateTime? quitDate,
    int? dailyCigaretteCount,
    int? cigarettesPerPack,
    double? packPrice,
    int? minutesPerCigarette,
    int? yearsSmoked,
    String? personalGoal,
    List<DreamChestGoal>? savingsGoals,
  }) {
    return DashboardState(
      quitDate: quitDate ?? this.quitDate,
      dailyCigaretteCount: dailyCigaretteCount ?? this.dailyCigaretteCount,
      cigarettesPerPack: cigarettesPerPack ?? this.cigarettesPerPack,
      packPrice: packPrice ?? this.packPrice,
      minutesPerCigarette: minutesPerCigarette ?? this.minutesPerCigarette,
      yearsSmoked: yearsSmoked ?? this.yearsSmoked,
      personalGoal: personalGoal ?? this.personalGoal,
      savingsGoals: savingsGoals ?? this.savingsGoals,
    );
  }
}

@riverpod
class DashboardNotifier extends _$DashboardNotifier {
  @override
  DashboardState build() {
    _loadData();
    return DashboardState(quitDate: DateTime.now());
  }

  Future<void> _loadData() async {
    final IsarService isar = ref.read(isarServiceProvider);
    final Isar db = await isar.db;
    final List<DreamChestGoal> goals = await db.dreamChestGoals.where().findAll();
    
    final UserStats? stats = await isar.getUserStats();
    if (stats != null) {
      state = state.copyWith(
        quitDate: stats.quitDate,
        dailyCigaretteCount: stats.dailyConsumption,
        cigarettesPerPack: stats.cigarettesInPacket,
        packPrice: stats.packetCost,
        yearsSmoked: stats.yearsSmoked,
        personalGoal: stats.dreamChestName ?? '',
        savingsGoals: goals,
      );
    } else {
      state = state.copyWith(savingsGoals: goals);
    }
  }

  void updateState(DashboardState newState) {
    state = newState;
    _saveToIsar(newState);
  }

  Future<void> _saveToIsar(DashboardState s) async {
    final IsarService isar = ref.read(isarServiceProvider);
    final UserStats stats = await isar.getUserStats() ?? UserStats();
    stats.quitDate = s.quitDate;
    stats.dailyConsumption = s.dailyCigaretteCount;
    stats.cigarettesInPacket = s.cigarettesPerPack;
    stats.packetCost = s.packPrice;
    stats.yearsSmoked = s.yearsSmoked;
    stats.dreamChestName = s.personalGoal;
    await isar.saveUserStats(stats);
  }

  Future<void> addSavingsGoal(String title, double amount, String icon) async {
    final DreamChestGoal goal = DreamChestGoal(
      title: title,
      targetAmount: amount,
      iconPath: icon,
      createdAt: DateTime.now(),
    );
    
    final IsarService isar = ref.read(isarServiceProvider);
    final Isar db = await isar.db;
    await db.writeTxn(() => db.dreamChestGoals.put(goal));
    await _loadData();
  }

  Future<void> updateSavingsGoalPrice(String title, double newAmount, {String? iconPath, int? id}) async {
    final IsarService isar = ref.read(isarServiceProvider);
    final Isar db = await isar.db;

    if (id != null && id > 0) {
      final DreamChestGoal? existing = await db.dreamChestGoals.get(id);
      if (existing != null) {
        existing.targetAmount = newAmount;
        await db.writeTxn(() => db.dreamChestGoals.put(existing));
      } else {
        final DreamChestGoal newGoal = DreamChestGoal(
          title: title,
          targetAmount: newAmount,
          iconPath: iconPath ?? "🎁",
          createdAt: DateTime.now(),
        )..id = id;
        await db.writeTxn(() => db.dreamChestGoals.put(newGoal));
      }
    } else {
      final List<DreamChestGoal> goals = await db.dreamChestGoals.where().findAll();
      final DreamChestGoal? match = goals.where((g) => g.title == title).firstOrNull;
      if (match != null) {
        match.targetAmount = newAmount;
        await db.writeTxn(() => db.dreamChestGoals.put(match));
      } else {
        final DreamChestGoal newGoal = DreamChestGoal(
          title: title,
          targetAmount: newAmount,
          iconPath: iconPath ?? "🎁",
          createdAt: DateTime.now(),
        );
        await db.writeTxn(() => db.dreamChestGoals.put(newGoal));
      }
    }
    await _loadData();
  }

  Future<void> deleteSavingsGoal(int id) async {
    final IsarService isar = ref.read(isarServiceProvider);
    final Isar db = await isar.db;
    await db.writeTxn(() => db.dreamChestGoals.delete(id));
    await _loadData();
  }

  Future<void> resetData() async {
    final IsarService isar = ref.read(isarServiceProvider);
    final Isar db = await isar.db;
    await db.writeTxn(() async {
      await db.dreamChestGoals.clear();
      await db.userStats.clear();
      await db.urgeLogs.clear();
      await db.relapseLogs.clear();
    });
    state = DashboardState(quitDate: DateTime.now());
  }
}
