import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DebugTimeTheme {
  realTime('Gerçek Zaman'),
  morning('Sabah (08:00)'),
  afternoon('Öğle (13:00)'),
  evening('Akşam (19:00)'),
  night('Gece (23:00)');

  final String label;
  const DebugTimeTheme(this.label);
}

class DebugTimeNotifier extends StateNotifier<DebugTimeTheme> {
  DebugTimeNotifier() : super(DebugTimeTheme.realTime);

  void setTheme(DebugTimeTheme theme) {
    state = theme;
  }
}

final StateNotifierProvider<DebugTimeNotifier, DebugTimeTheme> debugTimeProvider =
    StateNotifierProvider<DebugTimeNotifier, DebugTimeTheme>((StateNotifierProviderRef<DebugTimeNotifier, DebugTimeTheme> ref) {
  return DebugTimeNotifier();
});
