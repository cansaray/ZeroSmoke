import 'package:flutter_riverpod/flutter_riverpod.dart';

class PerformanceState {
  final double blurFactor;
  final int particleMultiplier;

  PerformanceState({
    this.blurFactor = 1.0,
    this.particleMultiplier = 1,
  });

  PerformanceState copyWith({
    double? blurFactor,
    int? particleMultiplier,
  }) {
    return PerformanceState(
      blurFactor: blurFactor ?? this.blurFactor,
      particleMultiplier: particleMultiplier ?? this.particleMultiplier,
    );
  }
}

final performanceProvider = StateNotifierProvider<PerformanceNotifier, PerformanceState>((ref) {
  return PerformanceNotifier();
});

class PerformanceNotifier extends StateNotifier<PerformanceState> {
  PerformanceNotifier() : super(PerformanceState());
}
