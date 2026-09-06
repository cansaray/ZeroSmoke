import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'stats_provider.dart';
import '../../models/health_milestone.dart';

class MilestoneLockState {
  final List<HealthMilestone> milestones;
  final Duration activeQuitDuration;
  final bool isRelapsed;

  const MilestoneLockState({
    required this.milestones,
    required this.activeQuitDuration,
    required this.isRelapsed,
  });
}

/// Relapse Protection Handler & Milestone Lock Engine
final healthMilestoneLockEngineProvider = Provider<MilestoneLockState>((ref) {
  final QuitStats? stats = ref.watch(quitStatsProvider).value;
  final Duration elapsed = stats?.duration ?? Duration.zero;

  final List<HealthMilestone> evaluatedMilestones = HealthMilestone.defaultMilestones.map((milestone) {
    final double computedProgress = (elapsed.inSeconds / milestone.targetDuration.inSeconds).clamp(0.0, 1.0);
    final bool unlocked = computedProgress >= 1.0;

    return milestone.copyWith(
      progress: computedProgress,
      isUnlocked: unlocked,
    );
  }).toList();

  return MilestoneLockState(
    milestones: evaluatedMilestones,
    activeQuitDuration: elapsed,
    isRelapsed: elapsed.inSeconds < 60,
  );
});
