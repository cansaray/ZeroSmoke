import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/analytics_calculation_engine.dart';
import '../providers/mood_history_provider.dart';
import 'metric_info_dialog.dart';

/// 7-Day Willpower & Mood Trend Chart Component
class MoodTrendChartCard extends ConsumerWidget {
  const MoodTrendChartCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color barColor = Color(0xFF38BDF8);
    const Color cardBg = Color(0x0DFFFFFF); // Colors.white.withValues(alpha: 0.05)
    const Color borderColor = Color(0x19FFFFFF); // Colors.white.withValues(alpha: 0.1)

    final List<MoodEntry> history = ref.watch(moodHistoryProvider);
    
    // Domain Isolation: Process mood chart data via AnalyticsCalculationEngine
    final List<MoodChartBarData> chartBars = AnalyticsCalculationEngine.processRecentMoodHistory(
      history,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: InkWell(
          onTap: () {
            showMetricInfoDialog(
              context,
              title: "İRADESEL MOOD GEÇMİŞİ",
              badgeText: "Duygu-Durum Analizi",
              description:
                  "Nikotin yoksunluğu ilk haftalarda duygu-durum dalgalanmalarına yol açar. Mood takibi, duygusal tetikleyicilerinizi tespit edip iradenizi korumanıza yardımcı olur.",
              icon: Icons.show_chart_rounded,
              accentColor: barColor,
              keyTakeaways: [
                {
                  "label": "Son 7 Gün",
                  "value": "Anlık kaydettiğiniz ruh hali seviyeleri grafiğe dökülür."
                },
                {
                  "label": "Duygusal Stabilite",
                  "value": "Sigarasız süre uzadıkça duygu-durum dalgalanmaları %85 azalır."
                },
              ],
            );
          },
          borderRadius: BorderRadius.circular(20),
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
                      child: const Icon(Icons.show_chart_rounded, color: barColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            "İRADESEL MOOD GEÇMİŞİ",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                              color: barColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Haftalık Duygu Trendi",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: Colors.white38,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

              // 7-Day Discrete Emoji & Bar Trend Visualizer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: chartBars.isEmpty
                    ? <Widget>[
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              "Henüz kaydedilmiş mood geçmişiniz bulunmuyor.",
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        )
                      ]
                    : List.generate(chartBars.length, (int index) {
                        final MoodChartBarData item = chartBars[index];

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              item.emoji,
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 48,
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: 8,
                                height: 48 * item.heightFactor,
                                decoration: BoxDecoration(
                                  color: barColor.withValues(alpha: 0.4 + (0.6 * item.heightFactor)),
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: <BoxShadow>[
                                    BoxShadow(
                                      color: barColor.withValues(alpha: 0.3 * item.heightFactor),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.dayName,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white70,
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
    ),
  );
}
}
