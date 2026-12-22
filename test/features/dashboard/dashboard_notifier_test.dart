import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_smoke/features/dashboard/domain/models/dream_chest_goal.dart';
import 'package:zero_smoke/features/dashboard/domain/models/user_stats.dart';
import 'package:zero_smoke/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/dashboard_provider.dart';

class _FakeDashboardRepository implements DashboardRepository {
  UserStats? stats;
  final List<DreamChestGoal> goals = <DreamChestGoal>[];
  int _nextId = 1;

  @override
  Future<UserStats?> getUserStats() async => stats;

  @override
  Future<void> saveUserStats(UserStats newStats) async {
    stats = newStats;
  }

  @override
  Future<List<DreamChestGoal>> getSavingsGoals() async => List<DreamChestGoal>.from(goals);

  @override
  Future<void> addSavingsGoal(DreamChestGoal goal) async {
    goal.id = _nextId++;
    goals.add(goal);
  }

  @override
  Future<void> upsertSavingsGoalPrice({
    required String title,
    required double newAmount,
    String? iconPath,
    int? id,
  }) async {
    final int index = id != null
        ? goals.indexWhere((DreamChestGoal g) => g.id == id)
        : goals.indexWhere((DreamChestGoal g) => g.title == title);

    if (index != -1) {
      goals[index].targetAmount = newAmount;
    } else {
      goals.add(
        DreamChestGoal(
          title: title,
          targetAmount: newAmount,
          iconPath: iconPath ?? '🎁',
          createdAt: DateTime.now(),
        )..id = id ?? _nextId++,
      );
    }
  }

  @override
  Future<void> deleteSavingsGoal(int id) async {
    goals.removeWhere((DreamChestGoal g) => g.id == id);
  }

  @override
  Future<void> resetAllDashboardData() async {
    stats = null;
    goals.clear();
  }
}

void main() {
  group('DashboardNotifier', () {
    test('loads initial stats and goals from repository', () async {
      final _FakeDashboardRepository fakeRepo = _FakeDashboardRepository();
      final DateTime quitDate = DateTime(2026);
      fakeRepo.stats = UserStats()
        ..quitDate = quitDate
        ..dailyConsumption = 15
        ..cigarettesInPacket = 20
        ..packetCost = 95.0
        ..yearsSmoked = 7
        ..dreamChestName = 'Tatil';
      fakeRepo.goals.add(DreamChestGoal(title: 'Kulaklık', targetAmount: 2500.0)..id = 1);

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          dashboardRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      final ProviderSubscription<DashboardState> sub = container.listen(
        dashboardNotifierProvider,
        (DashboardState? prev, DashboardState next) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);

      await Future<void>.delayed(Duration.zero);

      final DashboardState state = container.read(dashboardNotifierProvider);
      expect(state.quitDate, quitDate);
      expect(state.dailyCigaretteCount, 15);
      expect(state.packPrice, 95.0);
      expect(state.yearsSmoked, 7);
      expect(state.personalGoal, 'Tatil');
      expect(state.savingsGoals.length, 1);
      expect(state.savingsGoals.first.title, 'Kulaklık');
    });

    test('adds, updates, deletes savings goals and resets data', () async {
      final _FakeDashboardRepository fakeRepo = _FakeDashboardRepository();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          dashboardRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      final DashboardNotifier notifier = container.read(dashboardNotifierProvider.notifier);
      await notifier.addSavingsGoal('Bisiklet', 12000.0, '🚲');

      DashboardState state = container.read(dashboardNotifierProvider);
      expect(state.savingsGoals.length, 1);
      expect(state.savingsGoals.first.targetAmount, 12000.0);

      final int goalId = state.savingsGoals.first.id;
      await notifier.updateSavingsGoalPrice('Bisiklet', 15000.0, id: goalId);
      state = container.read(dashboardNotifierProvider);
      expect(state.savingsGoals.first.targetAmount, 15000.0);

      await notifier.deleteSavingsGoal(goalId);
      state = container.read(dashboardNotifierProvider);
      expect(state.savingsGoals, isEmpty);

      await notifier.addSavingsGoal('Saat', 5000.0, '⌚');
      await notifier.resetData();
      state = container.read(dashboardNotifierProvider);
      expect(state.savingsGoals, isEmpty);
      expect(fakeRepo.stats, isNull);
    });
  });
}
