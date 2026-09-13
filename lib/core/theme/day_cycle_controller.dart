import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'day_cycle_theme.dart';

final dayCycleThemeProvider = Provider<DayCycleTheme>((ref) {
  return DayCycleTheme.dark;
});

class DayCycleThemeState {
  final DayCycleTheme currentTheme;
  const DayCycleThemeState({required this.currentTheme});
}

final dayCycleStateProvider = Provider<DayCycleThemeState>((ref) {
  return const DayCycleThemeState(currentTheme: DayCycleTheme.dark);
});

class DayCycleController extends ChangeNotifier {
  TimeOfDay? get simulatedTime => null;
  void clearSimulatedTime() {}
  void setSimulatedTime(TimeOfDay time) {}
}

final dayCycleControllerProvider = ChangeNotifierProvider<DayCycleController>((ref) {
  return DayCycleController();
});

final isMasterThemeEnabledProvider = StateProvider<bool>((ref) => false);
