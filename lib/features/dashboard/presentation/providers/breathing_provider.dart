import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum BreathingPhase { inhale, hold, exhale, idle }

class BreathingState {
  final BreathingPhase phase;
  final int remainingSeconds;
  final int currentCycle;
  final int totalCycles;

  BreathingState({
    this.phase = BreathingPhase.idle,
    this.remainingSeconds = 4,
    this.currentCycle = 1,
    this.totalCycles = 6,
  });

  bool get isBreathing => phase != BreathingPhase.idle;

  BreathingState copyWith({
    BreathingPhase? phase,
    int? remainingSeconds,
    int? currentCycle,
    int? totalCycles,
  }) {
    return BreathingState(
      phase: phase ?? this.phase,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      currentCycle: currentCycle ?? this.currentCycle,
      totalCycles: totalCycles ?? this.totalCycles,
    );
  }
}

class BreathingNotifier extends StateNotifier<BreathingState> {
  BreathingNotifier() : super(BreathingState());

  Timer? _timer;

  void startExercise() {
    state = BreathingState(phase: BreathingPhase.inhale);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds > 1) {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      } else {
        _nextPhase();
      }
    });
  }

  void _nextPhase() {
    if (state.phase == BreathingPhase.inhale) {
      state = state.copyWith(phase: BreathingPhase.hold, remainingSeconds: 4);
    } else if (state.phase == BreathingPhase.hold) {
      state = state.copyWith(phase: BreathingPhase.exhale, remainingSeconds: 4);
    } else if (state.phase == BreathingPhase.exhale) {
      if (state.currentCycle < state.totalCycles) {
        state = state.copyWith(
          phase: BreathingPhase.inhale,
          remainingSeconds: 4,
          currentCycle: state.currentCycle + 1,
        );
      } else {
        stopExercise();
      }
    }
  }

  void stopExercise() {
    _timer?.cancel();
    state = state.copyWith(phase: BreathingPhase.idle);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final breathingProvider = StateNotifierProvider<BreathingNotifier, BreathingState>((ref) {
  return BreathingNotifier();
});
