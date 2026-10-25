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
    const Color cardBg = Color(0x0DFFFFFF);
    const Color borderColor = Color(0x19FFFFFF);

    final List<MoodEntry> history = ref.watch(moodHistoryProvider);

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
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF10B981).withValues(alpha: 0.35),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.trending_up_rounded, size: 12, color: Color(0xFF10B981)),
                          const SizedBox(width: 4),
                          Text(
                            "STABİL",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF10B981),
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 7-Day High Precision Mood Trend Chart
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
                          final double heightFactor = item.heightFactor.clamp(0.2, 1.0);

                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                item.emoji,
                                style: const TextStyle(fontSize: 18),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 56,
                                alignment: Alignment.bottomCenter,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 400),
                                  width: 10,
                                  height: 56 * heightFactor,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0xFF00E5FF),
                                        Color(0xFF38BDF8),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                    boxShadow: <BoxShadow>[
                                      BoxShadow(
                                        color: barColor.withValues(alpha: 0.40 * heightFactor),
                                        blurRadius: 8,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.dayName,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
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
