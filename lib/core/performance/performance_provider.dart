import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PerformanceState {
  final bool isLiteMode;
  final double blurFactor;
  final int particleMultiplier;

  PerformanceState({
    required this.isLiteMode,
    required this.blurFactor,
    required this.particleMultiplier,
  });

  PerformanceState copyWith({
    bool? isLiteMode,
    double? blurFactor,
    int? particleMultiplier,
  }) {
    return PerformanceState(
      isLiteMode: isLiteMode ?? this.isLiteMode,
      blurFactor: blurFactor ?? this.blurFactor,
      particleMultiplier: particleMultiplier ?? this.particleMultiplier,
    );
  }
}

final performanceProvider = StateNotifierProvider<PerformanceNotifier, PerformanceState>((ref) {
  return PerformanceNotifier();
});

class PerformanceNotifier extends StateNotifier<PerformanceState> {
  PerformanceNotifier() : super(PerformanceState(
    isLiteMode: false,
    blurFactor: 1.0,
    particleMultiplier: 1,
  )) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLiteMode = prefs.getBool('performance_lite_mode') ?? false;
    
    state = PerformanceState(
      isLiteMode: savedLiteMode,
      blurFactor: savedLiteMode ? 0.0 : 1.0, // GPU Optimization: 0.0 for static opacity
      particleMultiplier: savedLiteMode ? 0 : 1,
    );
  }

  Future<void> toggleLiteMode() async {
    final newMode = !state.isLiteMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('performance_lite_mode', newMode);
    
    state = state.copyWith(
      isLiteMode: newMode,
      blurFactor: newMode ? 0.0 : 1.0,
      particleMultiplier: newMode ? 0 : 1,
    );
  }
}
