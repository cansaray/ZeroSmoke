import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/pdf_report_service.dart';
import '../../domain/analytics_calculation_engine.dart';
import '../providers/analytics_provider.dart';
import '../providers/mood_history_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/willpower_score_provider.dart';
import '../widgets/bento_grid_showcase.dart';
import '../widgets/mood_trend_chart.dart';
import '../widgets/hydration_analytics_card.dart';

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

          // 2. High-Performance CustomScrollView with Slivers
          analyticsAsync.when(
            data: (AnalyticsData analytics) => CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: <Widget>[
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 120 + bottomInset),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(
                      <Widget>[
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
                      ],
                    ),
                  ),
                ),
              ],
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
                ],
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
    );
  }
}
