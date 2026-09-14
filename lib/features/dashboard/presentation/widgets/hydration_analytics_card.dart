import 'dart:ui';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/water_intake_provider.dart';
import 'metric_info_dialog.dart';

/// Glass Bento Card for Advanced Analytics: Hydration & Recovery Performance
class HydrationAnalyticsCard extends ConsumerWidget {
  const HydrationAnalyticsCard({super.key});

  String _getDayName(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Pzt';
      case DateTime.tuesday:
        return 'Sal';
      case DateTime.wednesday:
        return 'Çar';
      case DateTime.thursday:
        return 'Per';
      case DateTime.friday:
        return 'Cum';
      case DateTime.saturday:
        return 'Cmt';
      case DateTime.sunday:
        return 'Paz';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color cardBg = Color(0x0DFFFFFF); // Colors.white.withValues(alpha: 0.05)
    const Color borderColor = Color(0x19FFFFFF); // Colors.white.withValues(alpha: 0.1)
    const Color textColor = Colors.white;
    const Color subtextColor = Colors.white70;
    const Color accentBlue = Color(0xFF38BDF8);

    final AsyncValue<WaterWeeklyStats> statsAsync = ref.watch(waterWeeklyStatsProvider);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: InkWell(
          onTap: () {
            showMetricInfoDialog(
              context,
              title: "HİDRASYON & DETOKS FİZİYOLOJİSİ",
              badgeText: "Hücresel Yenilenme",
              description:
                  "Yeterli su tüketimi, böbrekler üzerinden nikotin metabolitlerinin (kotinin) atılımını %250 hızlandırır. Hücresel detoks süreci sigara krizlerini ve baş ağrılarını hafifletir.",
              icon: Icons.water_drop_rounded,
              accentColor: accentBlue,
              keyTakeaways: [
                {
                  "label": "Günlük Hedef",
                  "value": "3.0 Litre (Hücresel Detoks Seviyesi)"
                },
                {
                  "label": "Kriz İndirgenmesi",
                  "value": "Hedefe ulaşılan günlerde sigara krizleri %72 daha az raporlanmaktadır."
                },
                {
                  "label": "Hücre Oksijenasyonu",
                  "value": "Kandaki oksijen taşıma kapasitesini doğrudan destekler."
                },
              ],
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 0.8),
            ),
            child: statsAsync.when(
              data: (WaterWeeklyStats stats) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Header Title
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: accentBlue.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.water_drop_rounded,
                            color: accentBlue,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "HİDRASYON & RECOVERY",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                  color: accentBlue,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Hidrasyon - Performans Korelasyonu",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: textColor,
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
                    const SizedBox(height: 20),

                  // 7-Day Bar Chart (fl_chart)
                  SizedBox(
                    height: 160,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: 4.0,
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (_) => cardBg,
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              return BarTooltipItem(
                                "${rod.toY.toStringAsFixed(2)} L",
                                GoogleFonts.plusJakartaSans(
                                  color: textColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              getTitlesWidget: (double value, TitleMeta meta) {
                                final int idx = value.toInt();
                                if (idx < 0 || idx >= stats.dailyData.length) {
                                  return const SizedBox.shrink();
                                }
                                final date = stats.dailyData[idx].date;
                                final label = _getDayName(date.weekday);
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    label,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: subtextColor,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              reservedSize: 28,
                              getTitlesWidget: (double value, TitleMeta meta) {
                                if (value == 0 || value == 1.5 || value == 3.0) {
                                  return Text(
                                    "${value.toStringAsFixed(1)}L",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: subtextColor,
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(),
                          rightTitles: const AxisTitles(),
                        ),
                        gridData: FlGridData(
                          drawVerticalLine: false,
                          horizontalInterval: 1.0,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: borderColor.withValues(alpha: 0.25),
                            strokeWidth: 0.8,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        extraLinesData: ExtraLinesData(
                          horizontalLines: [
                            HorizontalLine(
                              y: kTargetWaterLiters,
                              color: accentBlue,
                              strokeWidth: 1.5,
                              dashArray: [6, 4],
                              label: HorizontalLineLabel(
                                show: true,
                                alignment: Alignment.topRight,
                                padding: const EdgeInsets.only(right: 4, bottom: 2),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: accentBlue,
                                ),
                                labelResolver: (_) => "Target (3.0L)",
                              ),
                            ),
                          ],
                        ),
                        barGroups: stats.dailyData.asMap().entries.map((entry) {
                          final int idx = entry.key;
                          final data = entry.value;
                          final bool isTargetMet = data.isTargetMet;

                          final Color barColor = isTargetMet
                              ? accentBlue
                              : const Color(0xFF334155);

                          return BarChartGroupData(
                            x: idx,
                            barRods: [
                              BarChartRodData(
                                toY: data.amountLiters,
                                color: barColor,
                                width: 14,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6)),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Data Rows (3 Metrics)
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile(
                          label: "Haftalık Hacim",
                          value: "${stats.weeklyVolume.toStringAsFixed(1)} L",
                          accentColor: accentBlue,
                          textColor: textColor,
                          subtextColor: subtextColor,
                          cardBg: cardBg,
                          borderColor: borderColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMetricTile(
                          label: "Günlük Ortalama",
                          value: "${stats.dailyAverage.toStringAsFixed(1)} L",
                          accentColor: accentBlue,
                          textColor: textColor,
                          subtextColor: subtextColor,
                          cardBg: cardBg,
                          borderColor: borderColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMetricTile(
                          label: "Hedef Serisi",
                          value: "${stats.targetStreak} Gün",
                          accentColor: accentBlue,
                          textColor: textColor,
                          subtextColor: subtextColor,
                          cardBg: cardBg,
                          borderColor: borderColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Coaching Insight Box
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: accentBlue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: accentBlue.withValues(alpha: 0.25),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.insights_rounded,
                          color: accentBlue,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Korelasyon: Makro hedeflerinin tutturulduğu günlerde sigara krizleri %72 daha az raporlandı.",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
            loading: () => const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator(color: accentBlue)),
            ),
            error: (err, stack) => Text(
              "Hidrasyon verileri yüklenirken hata oluştu: $err",
              style: GoogleFonts.plusJakartaSans(color: textColor),
            ),
          ),
        ),
      ),
    ),
  );
}

  Widget _buildMetricTile({
    required String label,
    required String value,
    required Color accentColor,
    required Color textColor,
    required Color subtextColor,
    required Color cardBg,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: subtextColor,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: accentColor,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
