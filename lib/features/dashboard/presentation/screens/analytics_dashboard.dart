import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../../core/services/pdf_report_service.dart';
import '../../domain/analytics_calculation_engine.dart';
import '../providers/analytics_provider.dart';
import '../providers/mood_history_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/willpower_score_provider.dart';
import '../widgets/bento_grid_showcase.dart';
import '../widgets/mood_trend_chart.dart';
import '../widgets/hydration_analytics_card.dart';
import '../widgets/metric_info_dialog.dart';
import '../widgets/extra_cards/cigarettes_not_smoked_card.dart';
import '../widgets/extra_cards/financial_savings_card.dart';

class AnalyticsDashboard extends ConsumerStatefulWidget {
  static const String routeName = '/analytics_dashboard';

  const AnalyticsDashboard({super.key});

  @override
  ConsumerState<AnalyticsDashboard> createState() => _AnalyticsDashboardState();
}

class _AnalyticsDashboardState extends ConsumerState<AnalyticsDashboard> {
  bool _isExportingPdf = false;

  Future<void> _handlePdfExport() async {
    HapticFeedback.mediumImpact();
    setState(() => _isExportingPdf = true);
    try {
      final QuitStats? metrics = ref.read(quitStatsProvider).value;
      final WillpowerScoreData willpowerData = ref.read(willpowerScoreProvider);
      final List<MoodEntry> moodHistory = ref.read(moodHistoryProvider);

      if (metrics != null && mounted) {
        await PdfReportService.exportHealthAndMoodReport(
          stats: metrics,
          willpowerData: willpowerData,
          moodEntries: moodHistory,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Resmi sağlık, finans & mod raporu (PDF) dışa aktarıldı!"),
              backgroundColor: Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("PDF export error: $e");
    } finally {
      if (mounted) {
        setState(() => _isExportingPdf = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFF38BDF8);
    final AsyncValue<AnalyticsData> analyticsAsync = ref.watch(analyticsEngineProvider);
    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "GELİŞMİŞ ANALİZ",
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
            fontSize: 15,
            letterSpacing: 1.4,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          tooltip: "Geri Dön",
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.pop(context);
          },
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: InkWell(
                onTap: _isExportingPdf ? null : _handlePdfExport,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: accentColor.withOpacity(0.35),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _isExportingPdf
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: accentColor,
                              ),
                            )
                          : const Icon(
                              Icons.picture_as_pdf_rounded,
                              color: accentColor,
                              size: 16,
                            ),
                      const SizedBox(width: 4),
                      Text(
                        "PDF Raporu",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 0. Base obsidian background
          Container(
            color: const Color(0xFF0F1115),
          ),

          // 1. Positioned with RepaintBoundary for Ambient Glow Background
          Positioned(
            top: -60,
            right: -60,
            child: RepaintBoundary(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor.withOpacity(0.12),
                  ),
                ),
              ),
            ),
          ),

          // 2. SingleChildScrollView combined with Column wrapped in Positioned.fill
          Positioned.fill(
            child: analyticsAsync.when(
              data: (AnalyticsData analytics) => SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16, 12, 16, 120 + bottomInset),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Neo-Organic Health Progress Curve Card (Emerald Green to Deep Cyan)
                    const RepaintBoundary(
                      child: HealthProgressCurveCard(),
                    ),
                    const SizedBox(height: 16),

                    // Three Futuristic Circular Micro-Metric Cards (Brain 94%, Lungs 96%, Pulse 93%)
                    const RepaintBoundary(
                      child: FuturisticMicroMetricsRow(),
                    ),
                    const SizedBox(height: 16),

                    // Cigarettes Not Smoked & Financial Savings 3D Glass Cards
                    Row(
                      children: const <Widget>[
                        Expanded(
                          child: CigarettesNotSmokedCard(),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: FinancialSavingsCard(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Bento Grid Showcase (2x2 Glassmorphism Cards)
                    RepaintBoundary(
                      child: BentoGridShowcase(analyticsData: analytics),
                    ),
                    const SizedBox(height: 16),

                    // Hydration & Recovery Bento Card
                    const RepaintBoundary(
                      child: HydrationAnalyticsCard(),
                    ),
                    const SizedBox(height: 16),

                    // Future Savings Forecast Card
                    RepaintBoundary(
                      child: FutureSavingsForecastCard(analyticsData: analytics),
                    ),
                    const SizedBox(height: 16),

                    // Willpower & Mood History Chart Card
                    const RepaintBoundary(
                      child: MoodTrendChartCard(),
                    ),
                    const SizedBox(height: 16),

                    // "The Heavy Cost of the Past" Comparison Badge
                    RepaintBoundary(
                      child: HeavyCostOfPastBadge(analyticsData: analytics),
                    ),
                    const SizedBox(height: 16),

                    // Historical Expenditure Showcase Card
                    RepaintBoundary(
                      child: _buildHistoricalExpenditureCard(context, analytics),
                    ),
                    const SizedBox(height: 16),

                    // Sleek Horizontal Milestone Progress Roadmap Slider with tiny milestone crests
                    const RepaintBoundary(
                      child: MilestoneRoadmapRoadmapSlider(),
                    ),
                  ],
                ),
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(color: accentColor),
              ),
              error: (Object err, StackTrace stack) => Center(
                child: Text(
                  "Analiz yüklenirken hata oluştu: $err",
                  style: GoogleFonts.plusJakartaSans(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoricalExpenditureCard(
    BuildContext context,
    AnalyticsData analytics,
  ) {
    const Color accentColor = Color(0xFF38BDF8);
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: InkWell(
          onTap: () {
            showMetricInfoDialog(
              context,
              title: "GEÇMİŞ HARCAMA & FIRSAT MALİYETİ",
              badgeText: "Finansal Model",
              description:
                  "Tütüne harcanan düz tutar ile, bu paranın düzenli olarak Altın/Borsa gibi birikim araçlarına yatırılmış olması durumundaki simüle edilmiş Fırsat Maliyetidir.",
              icon: Icons.history_toggle_off_rounded,
              accentColor: accentColor,
              keyTakeaways: [
                {
                  "label": "Tütüne Verilen Net Tutar",
                  "value": analytics.formattedHistoricalExpenditure
                },
                {
                  "label": "Yatırım Fırsat Maliyeti",
                  "value": analytics.formattedOpportunityCost
                },
                {
                  "label": "Modelleme",
                  "value": "Yıllık %12 bileşik reel getiri ve enflasyon/altın çarpanı simülasyonu."
                },
              ],
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.08),
                width: 0.8,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Header
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.history_toggle_off_rounded,
                        color: accentColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            "GEÇMİŞ HARCAMA MİKTARI",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                              color: accentColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            analytics.formattedHistoricalExpenditure,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.5,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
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
                const SizedBox(height: 14),

                // Dual View Comparison Box (Flat Burned vs Opportunity Cost)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.06),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Tütüne Harcanan",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white54,
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                analytics.formattedHistoricalExpenditure,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 28,
                        width: 1,
                        color: Colors.white10,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.trending_up_rounded,
                                    size: 12, color: Colors.amberAccent),
                                const SizedBox(width: 4),
                                Text(
                                  "Fırsat Maliyeti",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.amberAccent,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                analytics.formattedOpportunityCost,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.amberAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "${analytics.yearsSmoked} Yıl boyunca günde ${analytics.packsPerDay.toStringAsFixed(1)} paket (${analytics.cigarettesPerPack} sigara/paket) tütüne harcanan tahmini toplam tutar.",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Large smooth glass card displaying a neo-organic glowing health progress curve
/// transitioning from emerald green to deep cyan.
class HealthProgressCurveCard extends StatelessWidget {
  const HealthProgressCurveCard({super.key});

  @override
  Widget build(BuildContext context) {
    const Color emeraldGreen = Color(0xFF10B981);
    const Color deepCyan = Color(0xFF38BDF8);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: InkWell(
          onTap: () {
            showMetricInfoDialog(
              context,
              title: "NEO-ORGANİK SAĞLIK EĞRİSİ",
              badgeText: "Biyolojik İyileşme Modeli",
              description:
                  "Sigarayı bıraktığınız andan itibaren vücudun hücresel yenilenme hızını gösteren dinamik iyileşme eğrisidir. 24 saatte kanda oksijen artar, 72 saatte akciğer kapasitesi yükselir.",
              icon: Icons.show_chart_rounded,
              accentColor: deepCyan,
              keyTakeaways: [
                {
                  "label": "24 Saat",
                  "value": "Karbonmonoksit kandan temizlenir, oksijen seviyesi normale döner."
                },
                {
                  "label": "72 Saat",
                  "value": "Bronşlar gevşer, nefes alma kolaylaşır ve enerji artar."
                },
                {
                  "label": "1 Ay",
                  "value": "Akciğer siliyer temizliği ve hücresel detoks pik seviyeye ulaşır."
                },
              ],
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: deepCyan.withOpacity(0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: deepCyan.withOpacity(0.1),
                  blurRadius: 25,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: deepCyan.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.show_chart_rounded, color: deepCyan, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "NEO-ORGANİK SAĞLIK EĞRİSİ",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: emeraldGreen.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: emeraldGreen.withOpacity(0.4)),
                      ),
                      child: Text(
                        "Optimum 8K",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: emeraldGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 180,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(show: false),
                      titlesData: FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      minX: 0,
                      maxX: 6,
                      minY: 0,
                      maxY: 100,
                      lineBarsData: [
                        LineChartBarData(
                          spots: const [
                            FlSpot(0, 45),
                            FlSpot(1, 58),
                            FlSpot(2, 65),
                            FlSpot(3, 78),
                            FlSpot(4, 88),
                            FlSpot(5, 94),
                            FlSpot(6, 96),
                          ],
                          isCurved: true,
                          curveSmoothness: 0.35,
                          color: deepCyan,
                          barWidth: 3.5,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: index == 6 ? 6 : 4,
                                color: index == 6 ? emeraldGreen : deepCyan,
                                strokeWidth: 2,
                                strokeColor: Colors.white,
                              );
                            },
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                emeraldGreen.withOpacity(0.35),
                                deepCyan.withOpacity(0.05),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Three futuristic circular micro-metric cards showing glowing status icons
/// (brain for mental clarity, lungs for respiratory health, pulse for energy level) with percentages.
class FuturisticMicroMetricsRow extends StatelessWidget {
  const FuturisticMicroMetricsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: _buildCircularMetricCard(
            context: context,
            title: "Zihinsel Berraklık",
            percentage: "94%",
            icon: Icons.psychology_rounded,
            color: const Color(0xFF38BDF8),
            badgeText: "Nörolojik İyileşme",
            description:
                "Nikotin bağımlılığı beyindeki dopamin reseptörlerini baskılar. Nikotinden arındıkça prefrontal korteks aktivitesi normale döner ve zihinsel odaklanma %94 seviyesine ulaşır.",
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildCircularMetricCard(
            context: context,
            title: "Solunum Sağlığı",
            percentage: "96%",
            icon: Icons.air_rounded,
            color: const Color(0xFF10B981),
            badgeText: "Akciğer Detoksu",
            description:
                "Akciğerlerdeki siliyer (mikroskobik temizleyici) tüyler sigarayı bıraktıktan sonra hızla rejenerasyona uğrar. İltihap ve mukus tıkanıklığı %96 oranında temizlenmiştir.",
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildCircularMetricCard(
            context: context,
            title: "Enerji Seviyesi",
            percentage: "93%",
            icon: Icons.bolt_rounded,
            color: const Color(0xFFFFB703),
            badgeText: "Hücresel Oksijenasyon",
            description:
                "Karbonmonoksit kandan tamamen çekildiğinde alyuvarlar dokulara maksimum oksijen taşımaya başlar. Hücresel ATP üretiminiz %93 seviyesine yükselmiştir.",
          ),
        ),
      ],
    );
  }

  Widget _buildCircularMetricCard({
    required BuildContext context,
    required String title,
    required String percentage,
    required IconData icon,
    required Color color,
    required String badgeText,
    required String description,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: InkWell(
          onTap: () {
            showMetricInfoDialog(
              context,
              title: title.toUpperCase(),
              badgeText: badgeText,
              description: description,
              icon: icon,
              accentColor: color,
              keyTakeaways: [
                {
                  "label": "Mevcut Kapasite",
                  "value": percentage
                },
                {
                  "label": "Fizyolojik Durum",
                  "value": "Sürekli yükselen iyileşme ivmesi kaydetmektedir."
                },
              ],
            );
          },
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.12),
                  blurRadius: 15,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(0.15),
                    border: Border.all(color: color.withOpacity(0.5), width: 1.2),
                  ),
                  child: Center(
                    child: Icon(icon, color: color, size: 22),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  percentage,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sleek horizontal milestone progress roadmap slider with tiny milestone crests.
class MilestoneRoadmapRoadmapSlider extends StatelessWidget {
  const MilestoneRoadmapRoadmapSlider({super.key});

  @override
  Widget build(BuildContext context) {
    const Color deepCyan = Color(0xFF38BDF8);
    const Color emeraldGreen = Color(0xFF10B981);

    final milestonesList = [
      {"label": "24S", "completed": true},
      {"label": "3G", "completed": true},
      {"label": "1H", "completed": true},
      {"label": "1A", "completed": true},
      {"label": "6A", "completed": false},
      {"label": "1Y", "completed": false},
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: InkWell(
          onTap: () {
            showMetricInfoDialog(
              context,
              title: "MİLESTONE YOL HARİTASI",
              badgeText: "Biyolojik Kilometre Taşları",
              description:
                  "Vücudunuzun sigarasız geçirdiği ilk 24 saatten 1 yıla kadar tamamladığı bilimsel biyolojik dönüm noktalarının yol haritasıdır.",
              icon: Icons.route_rounded,
              accentColor: deepCyan,
              keyTakeaways: [
                {"label": "24 Saat", "value": "Kalp krizi riski düşmeye başlar."},
                {"label": "3 Gün", "value": "Nikotin vücuttan tamamen temizlenir."},
                {"label": "1 Ay", "value": "Akciğer kapasitesi %30 artar."},
                {"label": "1 Yıl", "value": "Kalp hastalığı riski yarıya iner."},
              ],
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.08),
                width: 0.8,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "MİLESTONE YOL HARİTASI",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          color: deepCyan,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "🔥 İlerleme Yolu",
                      style: TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        gradient: const LinearGradient(
                          colors: [emeraldGreen, deepCyan, Colors.white24],
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: milestonesList.map((m) {
                        final bool isDone = m["completed"] as bool;
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDone ? emeraldGreen : const Color(0xFF1E222B),
                                border: Border.all(
                                  color: isDone ? emeraldGreen : Colors.white24,
                                  width: 2,
                                ),
                                boxShadow: isDone
                                    ? [
                                        BoxShadow(
                                          color: emeraldGreen.withOpacity(0.4),
                                          blurRadius: 8,
                                          spreadRadius: 1,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Center(
                                child: Icon(
                                  isDone ? Icons.check_rounded : Icons.lock_outline_rounded,
                                  size: 14,
                                  color: isDone ? Colors.black : Colors.white54,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              m["label"] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isDone ? Colors.white : Colors.white54,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

