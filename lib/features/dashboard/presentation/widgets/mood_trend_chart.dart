import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/mood_history_provider.dart';

/// 7-Day Willpower Trend (Son 7 Günün İrade Durumu) Chart Component
class MoodTrendChartCard extends ConsumerWidget {
  const MoodTrendChartCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<MoodEntry> history = ref.watch(moodHistoryProvider);
    final List<MoodEntry> recent7 = history.length > 7
        ? history.sublist(history.length - 7)
        : history;

    const Color activeColor = Color(0xFF00E5FF);

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.15), width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: activeColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.show_chart_rounded, color: activeColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          "SON 7 GÜNÜN İRADE TRENDİ",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: activeColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "İrade & His Durumu Geçmişi",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // 7-Day Discrete Emoji & Bar Trend Visualizer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(recent7.length, (int index) {
                  final MoodEntry entry = recent7[index];
                  final String dayName = DateFormat('E', 'tr_TR').format(entry.timestamp);
                  final double barHeightFactor = (entry.level / 4.0).clamp(0.25, 1.0);

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        entry.emoji,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 8,
                        height: 48 * barHeightFactor,
                        decoration: BoxDecoration(
                          color: entry.level >= 3 ? const Color(0xFF69F0AE) : Colors.amberAccent,
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: (entry.level >= 3 ? const Color(0xFF69F0AE) : Colors.amberAccent)
                                  .withValues(alpha: 0.5),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        dayName.toUpperCase(),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white60,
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
