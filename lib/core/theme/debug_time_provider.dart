import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DebugTimeTheme { realTime, morning, afternoon, evening, night }

final StateProvider<DebugTimeTheme> debugTimeProvider = StateProvider<DebugTimeTheme>((StateProviderRef<DebugTimeTheme> ref) {
  return DebugTimeTheme.realTime;
});
