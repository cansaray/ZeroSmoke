import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import 'stats_provider.dart';

final isMasterThemeEnabledProvider = Provider<bool>((ref) {
  final themeState = ref.watch(themeProvider);
  if (themeState.currentTheme.id == 'master') return true;
  final stats = ref.watch(quitStatsProvider).value;
  if (stats == null) return false;
  return stats.duration.inDays >= 100;
});

final masterThemeColorsProvider = Provider<List<Color>>((ref) {
  final isMaster = ref.watch(isMasterThemeEnabledProvider);
  if (isMaster) {
    return [const Color(0xFFFFD700), const Color(0xFFFFA500)]; // Gold gradient
  }
  return [Colors.cyanAccent, Colors.cyan]; // Default
});
