import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/models/dream_chest_goal.dart';
import '../../domain/models/user_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';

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
  DashboardRepository get _repository => ref.read(dashboardRepositoryProvider);
  bool _isDisposed = false;

  @override
  DashboardState build() {
    _isDisposed = false;
    ref.onDispose(() => _isDisposed = true);
    unawaited(_loadData());
    return DashboardState(quitDate: DateTime.now());
  }

  Future<void> _loadData() async {
    final List<DreamChestGoal> goals = await _repository.getSavingsGoals();
    final UserStats? stats = await _repository.getUserStats();
    if (_isDisposed) return;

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
    unawaited(_saveToRepository(newState));
  }

  Future<void> _saveToRepository(DashboardState s) async {
    final UserStats stats = await _repository.getUserStats() ?? UserStats();
    stats.quitDate = s.quitDate;
    stats.dailyConsumption = s.dailyCigaretteCount;
    stats.cigarettesInPacket = s.cigarettesPerPack;
    stats.packetCost = s.packPrice;
    stats.yearsSmoked = s.yearsSmoked;
    stats.dreamChestName = s.personalGoal;
    await _repository.saveUserStats(stats);
  }

  Future<void> addSavingsGoal(String title, double amount, String icon) async {
    final DreamChestGoal goal = DreamChestGoal(
      title: title,
      targetAmount: amount,
      iconPath: icon,
      createdAt: DateTime.now(),
    );

    await _repository.addSavingsGoal(goal);
    await _loadData();
  }

  Future<void> updateSavingsGoalPrice(String title, double newAmount, {String? iconPath, int? id}) async {
    await _repository.upsertSavingsGoalPrice(
      title: title,
      newAmount: newAmount,
      iconPath: iconPath,
      id: id,
    );
    await _loadData();
  }

  Future<void> deleteSavingsGoal(int id) async {
    await _repository.deleteSavingsGoal(id);
    await _loadData();
  }

  Future<void> resetData() async {
    await _repository.resetAllDashboardData();
    state = DashboardState(quitDate: DateTime.now());
  }
}
