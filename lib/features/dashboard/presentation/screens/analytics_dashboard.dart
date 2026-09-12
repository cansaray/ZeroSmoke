import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/pdf_report_service.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/analytics_calculation_engine.dart';
import '../providers/analytics_provider.dart';
import '../providers/mood_history_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/willpower_score_provider.dart';
import '../widgets/bento_grid_showcase.dart';
import '../widgets/mood_trend_chart.dart';
import '../widgets/hydration_analytics_card.dart';

/// Advanced Analysis & Statistics Screen (AnalyticsDashboard)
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
    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final AsyncValue<AnalyticsData> analyticsAsync = ref.watch(analyticsEngineProvider);

    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            theme.topSkyColor,
            theme.horizonColor,
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomAppBar(
          title: "GELİŞMİŞ ANALİZ & İSTATİSTİK",
          titleStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
            fontSize: 14,
            letterSpacing: 1.2,
            color: theme.textPrimary,
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.textPrimary, size: 20),
            tooltip: "Geri Dön",
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
          actions: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: InkWell(
                  onTap: _isExportingPdf ? null : _handlePdfExport,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: (theme.isLightPhase ? const Color(0xFF0284C7) : theme.accentColor)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (theme.isLightPhase ? const Color(0xFF0284C7) : theme.accentColor)
                            .withValues(alpha: 0.35),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _isExportingPdf
                            ? SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: theme.isLightPhase ? const Color(0xFF0284C7) : theme.accentColor,
                                ),
                              )
                            : Icon(
                                Icons.picture_as_pdf_rounded,
                                color: theme.isLightPhase ? const Color(0xFF0284C7) : theme.accentColor,
                                size: 16,
                              ),
                        const SizedBox(width: 4),
                        Text(
                          "PDF Raporu",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: theme.isLightPhase ? const Color(0xFF0284C7) : theme.accentColor,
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
        body: SafeArea(
          child: analyticsAsync.when(
            data: (AnalyticsData analytics) => SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 120 + bottomInset),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // 1. Bento Grid Showcase (2x2 Glassmorphism Cards)
                  BentoGridShowcase(analyticsData: analytics),
                  const SizedBox(height: 12),

                  // 2. Hydration and Recovery Bento Card
                  const HydrationAnalyticsCard(),
                  const SizedBox(height: 12),

                  // 3. Future Savings Projection Card (1 Month / 6 Months / 1 Year Simulator)
                  FutureSavingsForecastCard(analyticsData: analytics),
                  const SizedBox(height: 12),

                  // 3. Willpower & Mood History Chart Card
                  const MoodTrendChartCard(),
                  const SizedBox(height: 12),

                  // 4. "The Heavy Cost of the Past" Comparison Badge
                  HeavyCostOfPastBadge(analyticsData: analytics),
                  const SizedBox(height: 12),

                  // 5. Historical Expenditure Showcase Card
                  _buildHistoricalExpenditureCard(context, theme, analytics),
                ],
              ),
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (Object err, StackTrace stack) => Center(
              child: Text(
                "Analiz yüklenirken hata oluştu: $err",
                style: GoogleFonts.plusJakartaSans(color: theme.textPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoricalExpenditureCard(
    BuildContext context,
    DayCycleTheme theme,
    AnalyticsData analytics,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.isLightPhase
                ? Colors.white.withValues(alpha: 0.4)
                : Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: theme.isLightPhase
                  ? Colors.black.withValues(alpha: 0.06)
                  : Colors.white.withValues(alpha: 0.12),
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
                      color: (theme.isLightPhase ? const Color(0xFF0284C7) : theme.accentColor)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.history_toggle_off_rounded,
                      color: theme.isLightPhase ? const Color(0xFF0284C7) : theme.accentColor,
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
                            color: theme.isLightPhase ? const Color(0xFF0284C7) : theme.accentColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          analytics.formattedHistoricalExpenditure,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: theme.textPrimary,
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
                  color: theme.textSecondary,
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
