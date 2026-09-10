import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../providers/mood_history_provider.dart';

/// 7-Day Willpower & Mood Trend Chart Component
class MoodTrendChartCard extends ConsumerWidget {
  const MoodTrendChartCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final List<MoodEntry> history = ref.watch(moodHistoryProvider);
    final List<MoodEntry> recent7 = history.length > 7
        ? history.sublist(history.length - 7)
        : history;

    final Color barColor = theme.isLightPhase
        ? const Color(0xFF0284C7)
        : theme.accentColor;

    final Color cardBg = theme.isLightPhase
        ? Colors.white.withValues(alpha: 0.4)
        : Colors.white.withValues(alpha: 0.08);

    final Color borderColor = theme.isLightPhase
        ? Colors.black.withValues(alpha: 0.06)
        : Colors.white.withValues(alpha: 0.12);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: barColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.show_chart_rounded, color: barColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          "WILLPOWER & MOOD HISTORY",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            color: barColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Weekly Emotion Trend",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: theme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 7-Day Discrete Emoji & Bar Trend Visualizer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: recent7.isEmpty
                    ? <Widget>[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            "No mood history recorded yet",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: theme.textSecondary,
                            ),
                          ),
                        )
                      ]
                    : List.generate(recent7.length, (int index) {
                        final MoodEntry entry = recent7[index];
                        final String dayName = DateFormat('E', 'en_US').format(entry.timestamp);
                        final double barHeightFactor = (entry.level / 4.0).clamp(0.2, 1.0);

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              entry.emoji,
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 48,
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: 8,
                                height: 48 * barHeightFactor,
                                decoration: BoxDecoration(
                                  color: barColor.withValues(alpha: 0.4 + (0.6 * barHeightFactor)),
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: <BoxShadow>[
                                    BoxShadow(
                                      color: barColor.withValues(alpha: 0.3 * barHeightFactor),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              dayName.toUpperCase(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: theme.textSecondary,
                              ),
                            ),
                          ],
                        );
                      }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
