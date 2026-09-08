import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../domain/analytics_calculation_engine.dart';
import '../providers/analytics_provider.dart';
import '../widgets/bento_grid_showcase.dart';

/// Advanced Analysis & Statistics Screen (AnalyticsDashboard)
class AnalyticsDashboard extends ConsumerWidget {
  static const String routeName = '/analytics_dashboard';

  const AnalyticsDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        ),
        body: SafeArea(
          child: analyticsAsync.when(
            data: (AnalyticsData analytics) => SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // 1. Bento Grid Showcase (2x2 Glassmorphism Cards)
                  BentoGridShowcase(analyticsData: analytics),
                  const SizedBox(height: 12),

                  // 2. Future Savings Projection Card (1 Month / 6 Months / 1 Year Simulator)
                  FutureSavingsForecastCard(analyticsData: analytics),
                  const SizedBox(height: 12),

                  // 3. Historical Expenditure Showcase Card
                  _buildHistoricalExpenditureCard(context, theme, analytics),
                  const SizedBox(height: 12),

                  // 4. "The Heavy Cost of the Past" Comparison Badge
                  HeavyCostOfPastBadge(analyticsData: analytics),
                  const SizedBox(height: 12),

                  // 5. Sub-Charts Section (Blank Canvas Area)
                  const BlankSubChartsSection(),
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
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.ambientColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.history_toggle_off_rounded,
                      color: theme.accentColor,
                      size: 22,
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
                            color: theme.accentColor,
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
