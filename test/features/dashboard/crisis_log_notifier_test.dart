import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_smoke/features/dashboard/domain/models/dream_chest_goal.dart';
import 'package:zero_smoke/features/dashboard/domain/models/urge_log.dart';
import 'package:zero_smoke/features/dashboard/domain/models/user_stats.dart';
import 'package:zero_smoke/features/dashboard/domain/repositories/crisis_log_repository.dart';
import 'package:zero_smoke/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/crisis_log_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';

class _FakeCrisisLogRepository implements CrisisLogRepository {
  final List<UrgeLog> logs = <UrgeLog>[];

  @override
  Future<List<UrgeLog>> getUrgeLogs({int limit = 30, int offset = 0}) async {
    return List<UrgeLog>.from(logs);
  }

  @override
  Future<void> logUrge(UrgeLog log) async {
    logs.insert(0, log);
  }
}

class _FakeDashboardRepoForStats implements DashboardRepository {
  UserStats? stats;

  @override
  Future<UserStats?> getUserStats() async => stats;

  @override
  Future<void> saveUserStats(UserStats newStats) async => stats = newStats;

  @override
  Future<List<DreamChestGoal>> getSavingsGoals() async => <DreamChestGoal>[];

  @override
  Future<void> addSavingsGoal(DreamChestGoal goal) async {}

  @override
  Future<void> upsertSavingsGoalPrice({
    required String title,
    required double newAmount,
    String? iconPath,
    int? id,
  }) async {}

  @override
  Future<void> deleteSavingsGoal(int id) async {}

  @override
  Future<void> resetAllDashboardData() async => stats = null;
}

void main() {
  group('CrisisLogNotifier', () {
    test('analyzeSentiment classifies Turkish keywords accurately', () {
      expect(CrisisLogNotifier.analyzeSentiment('İş yerinde çok stres var'), 'Öfkeli');
      expect(CrisisLogNotifier.analyzeSentiment('Kendimi yalnız hissediyorum'), 'Hüzünlü');
      expect(CrisisLogNotifier.analyzeSentiment('Bugün çok mutlu ve heyecanlıyım'), 'Pozitif');
      expect(CrisisLogNotifier.analyzeSentiment('Kahve içtim'), 'Neutral');
      expect(CrisisLogNotifier.analyzeSentiment(null), 'Neutral');
    });

    test('logUrge persists urge log via repository and refreshes state', () async {
      final _FakeCrisisLogRepository fakeRepo = _FakeCrisisLogRepository();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          crisisLogRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      final ProviderSubscription<AsyncValue<List<UrgeLog>>> sub = container.listen(
        crisisLogNotifierProvider,
        (AsyncValue<List<UrgeLog>>? prev, AsyncValue<List<UrgeLog>> next) {},
      );
      addTearDown(sub.close);

      await container.read(crisisLogNotifierProvider.future);
      await container.read(crisisLogNotifierProvider.notifier).logUrge(
            intensity: 8,
            trigger: 'Stres',
            notes: 'Çok stresliyim',
          );

      final List<UrgeLog> logs = container.read(crisisLogNotifierProvider).value ?? <UrgeLog>[];
      expect(logs.length, 1);
      expect(logs.first.intensity, 8);
      expect(logs.first.sentiment, 'Öfkeli');
      expect(logs.first.trigger, 'Stres');
    });
  });

  group('UserStatsNotifier.reportRelapse', () {
    test('preserves yearsSmoked and accumulates totalVolumeSeconds on relapse', () async {
      final _FakeDashboardRepoForStats fakeRepo = _FakeDashboardRepoForStats()
        ..stats = (UserStats()
          ..id = 1
          ..uid = 'u1'
          ..quitDate = DateTime.now().subtract(const Duration(hours: 2))
          ..dailyConsumption = 20
          ..packetCost = 120.0
          ..cigarettesInPacket = 20
          ..yearsSmoked = 9
          ..totalVolumeSeconds = 1000
          ..userAge = 32);

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          dashboardRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      final ProviderSubscription<AsyncValue<UserStats?>> sub = container.listen(
        userStatsNotifierProvider,
        (AsyncValue<UserStats?>? prev, AsyncValue<UserStats?> next) {},
      );
      addTearDown(sub.close);

      await container.read(userStatsNotifierProvider.future);
      await container.read(userStatsNotifierProvider.notifier).reportRelapse();

      final UserStats? updated = container.read(userStatsNotifierProvider).value;
      expect(updated, isNotNull);
      expect(updated!.yearsSmoked, 9);
      expect(updated.uid, 'u1');
      expect(updated.userAge, 32);
      expect(updated.totalVolumeSeconds, greaterThanOrEqualTo(1000 + 7190));
    });
  });
}
