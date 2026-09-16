import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DayTurnGlowNotifier extends StateNotifier<bool> {
  DayTurnGlowNotifier() : super(false);

  Timer? _timer;

  void triggerGlow() {
    _timer?.cancel();
    state = true;
    _timer = Timer(const Duration(seconds: 1), () {
      if (mounted) {
        state = false;
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final StateNotifierProvider<DayTurnGlowNotifier, bool> dayTurnGlowProvider =
    StateNotifierProvider<DayTurnGlowNotifier, bool>((Ref ref) {
  return DayTurnGlowNotifier();
});
