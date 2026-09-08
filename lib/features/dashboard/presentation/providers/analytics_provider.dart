import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/analytics_calculation_engine.dart';
import 'stats_provider.dart';

/// Provider streaming real-time [AnalyticsData] calculations updated periodically.
final analyticsEngineProvider = StreamProvider<AnalyticsData>((ref) async* {
  // Watch UserStats
  final userStatsAsync = ref.watch(userStatsNotifierProvider);
  final stats = userStatsAsync.value;

  final int yearsSmoked = stats?.yearsSmoked ?? 5;
  final int cigarettesInPacket = (stats?.cigarettesInPacket != null && stats!.cigarettesInPacket > 0)
      ? stats.cigarettesInPacket
      : 20;
  final int dailyConsumption = stats?.dailyConsumption ?? 20;
  final double packsPerDay = dailyConsumption / cigarettesInPacket;
  final double packPrice = stats?.packetCost ?? 60.0;
  final DateTime quitDate = stats?.quitDate ?? DateTime.now();

  while (true) {
    yield AnalyticsCalculationEngine.calculate(
      quitDate: quitDate,
      yearsSmoked: yearsSmoked,
      packsPerDay: packsPerDay,
      cigarettesPerPack: cigarettesInPacket,
      packPrice: packPrice,
    );
    await Future.delayed(const Duration(milliseconds: 100));
  }
});
