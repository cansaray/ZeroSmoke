import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../domain/analytics_calculation_engine.dart';
import '../providers/willpower_score_provider.dart';

/// Bento Grid Metric Showcase displaying compact 2x2 frosted glassmorphism cards.
class BentoGridShowcase extends ConsumerWidget {
  final AnalyticsData analyticsData;

  const BentoGridShowcase({
    super.key,
    required this.analyticsData,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final WillpowerScoreData willpowerData = ref.watch(willpowerScoreProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Row 1: Card 1 (Past Balance) & Card 2 (Nicotine Load)
        Row(
          children: <Widget>[
            Expanded(
              child: _buildBentoCard(
                context: context,
                theme: theme,
                iconData: Icons.account_balance_wallet_rounded,
                title: "Past Balance",
                valueWidget: Text(
                  analyticsData.formattedHistoricalExpenditure.isEmpty
                      ? "₺474,500"
                      : analyticsData.formattedHistoricalExpenditure,
                  maxLines: 1,
                  softWrap: false,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: theme.isLightPhase ? const Color(0xFF0F172A) : Colors.white,
                    letterSpacing: -0.5,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildBentoCard(
                context: context,
                theme: theme,
                iconData: Icons.speed_rounded,
                title: "Nicotine Load",
                valueWidget: Text(
                  "${willpowerData.packYears.toStringAsFixed(1)} Pack/Year",
                  maxLines: 1,
                  softWrap: false,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: theme.isLightPhase ? const Color(0xFF0F172A) : Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                subBadge: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: (theme.isLightPhase ? const Color(0xFF0284C7) : theme.accentColor)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: (theme.isLightPhase ? const Color(0xFF0284C7) : theme.accentColor)
                          .withValues(alpha: 0.3),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    willpowerData.exposureCategory.isNotEmpty
                        ? willpowerData.exposureCategory
                        : "High Exposure",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: theme.isLightPhase ? const Color(0xFF0284C7) : theme.accentColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Row 2: Card 3 (Crave Control) & Card 4 (Willpower Performance)
        Row(
          children: <Widget>[
            Expanded(
              child: _buildBentoCard(
                context: context,
                theme: theme,
                iconData: Icons.shield_rounded,
                title: "Crave Control",
                valueWidget: Text(
                  "Resisted: ${willpowerData.totalCrisesResisted} • Urge: ${willpowerData.averageResistedIntensity.toStringAsFixed(1)}/10",
                  maxLines: 1,
                  softWrap: false,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: theme.isLightPhase ? const Color(0xFF0F172A) : Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildBentoCard(
                context: context,
                theme: theme,
                iconData: Icons.workspace_premium_rounded,
                title: "Willpower Performance",
                valueWidget: Text(
                  "${willpowerData.willpowerScore} Points • ${willpowerData.resilienceTier}",
                  maxLines: 1,
                  softWrap: false,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: theme.isLightPhase ? const Color(0xFF0F172A) : Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBentoCard({
    required BuildContext context,
    required DayCycleTheme theme,
    required IconData iconData,
    required String title,
    required Widget valueWidget,
    Widget? subBadge,
  }) {
    final Color cardBg = theme.isLightPhase
        ? Colors.white.withValues(alpha: 0.4)
        : Colors.white.withValues(alpha: 0.08);

    final Color borderColor = theme.isLightPhase
        ? Colors.black.withValues(alpha: 0.06)
        : Colors.white.withValues(alpha: 0.12);

    final Color iconColor = theme.isLightPhase
        ? const Color(0xFF0284C7)
        : theme.accentColor;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          constraints: const BoxConstraints(minHeight: 110),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              // Header Row: Icon + Title (Single line protected)
              Row(
                children: <Widget>[
                  Icon(
                    iconData,
                    size: 16,
                    color: iconColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        title,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.textSecondary,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Value & Optional Badge Area
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: valueWidget,
                    ),
                    if (subBadge != null) ...<Widget>[
                      const SizedBox(height: 4),
                      subBadge,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Future Savings Projection Card (1 Month / 6 Months / 1 Year Simulator)
class FutureSavingsForecastCard extends ConsumerWidget {
  final AnalyticsData analyticsData;

  const FutureSavingsForecastCard({
    super.key,
    required this.analyticsData,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    final List<_SavingsStep> steps = <_SavingsStep>[
      _SavingsStep(
        periodLabel: "1 Month",
        amountStr: analyticsData.formattedFutureSavings30Days,
      ),
      _SavingsStep(
        periodLabel: "6 Months",
        amountStr: analyticsData.formattedFutureSavings6Months,
      ),
      _SavingsStep(
        periodLabel: "1 Year",
        amountStr: analyticsData.formattedFutureSavings1Year,
      ),
    ];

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
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.accentColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: theme.accentColor.withValues(alpha: 0.35),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.auto_graph_rounded,
                          color: theme.accentColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "Smoke-Free Future Forecast",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: theme.textPrimary,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Horizontal Progress Line with Glowing Steps
              Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  // Glowing Horizontal Progress Line
                  Positioned(
                    left: 24,
                    right: 24,
                    top: 20,
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        gradient: LinearGradient(
                          colors: <Color>[
                            theme.accentColor.withValues(alpha: 0.5),
                            theme.accentColor,
                            theme.accentColor.withValues(alpha: 0.5),
                          ],
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: theme.accentColor.withValues(alpha: 0.6),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Step Bars
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: steps.map((_SavingsStep step) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          // Glowing Step Circle
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: theme.ambientColor.withValues(alpha: 0.90),
                              border: Border.all(
                                color: theme.accentColor,
                                width: 2,
                              ),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: theme.accentColor.withValues(alpha: 0.55),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                step.periodLabel,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  color: theme.accentColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Monetary Amount
                          Text(
                            step.amountStr,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: theme.textPrimary,
                              letterSpacing: -0.3,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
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
    );
  }
}

class _SavingsStep {
  final String periodLabel;
  final String amountStr;

  const _SavingsStep({
    required this.periodLabel,
    required this.amountStr,
  });
}

/// "The Heavy Cost of the Past" Comparison Badge
class HeavyCostOfPastBadge extends ConsumerWidget {
  final AnalyticsData analyticsData;

  const HeavyCostOfPastBadge({
    super.key,
    required this.analyticsData,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: theme.ambientColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.accentColor.withValues(alpha: 0.18),
              width: 0.8,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.accentColor.withValues(alpha: 0.15),
                ),
                child: Icon(
                  Icons.stars_rounded,
                  size: 18,
                  color: theme.accentColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      height: 1.4,
                      color: theme.textSecondary,
                    ),
                    children: <TextSpan>[
                      const TextSpan(
                        text: "You spent approximately ",
                      ),
                      TextSpan(
                        text: analyticsData.formattedHistoricalExpenditure,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      const TextSpan(
                        text: " on cigarettes in the past. Now, this money flows into your future!",
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Glassmorphism sub-charts section placeholder card (blank canvas for sub-charts).
class BlankSubChartsSection extends ConsumerWidget {
  const BlankSubChartsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: <Widget>[
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: theme.accentColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                "DETAYLI GRAFİK VE BÖLGE DETAYLARI",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: theme.textSecondary,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Sub-chart 1 Placeholder Card
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: double.infinity,
              height: 160,
              padding: const EdgeInsets.all(20),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        "Gelişmiş İyileşme Zaman Çizelgesi",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: theme.textPrimary,
                        ),
                      ),
                      Icon(
                        Icons.show_chart_rounded,
                        size: 20,
                        color: theme.accentColor,
                      ),
                    ],
                  ),
                  Expanded(
                    child: Center(
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[
                              theme.accentColor.withValues(alpha: 0.1),
                              theme.accentColor.withValues(alpha: 0.5),
                              theme.accentColor.withValues(alpha: 0.1),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    "Alt Grafik Alanı (Boş)",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: theme.textSecondary.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Sub-chart 2 Placeholder Card
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: double.infinity,
              height: 160,
              padding: const EdgeInsets.all(20),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        "Aylık Bütçe ve Harcama Tahmini",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: theme.textPrimary,
                        ),
                      ),
                      Icon(
                        Icons.bar_chart_rounded,
                        size: 20,
                        color: theme.accentColor,
                      ),
                    ],
                  ),
                  Expanded(
                    child: Center(
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[
                              theme.accentColor.withValues(alpha: 0.1),
                              theme.accentColor.withValues(alpha: 0.5),
                              theme.accentColor.withValues(alpha: 0.1),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    "Alt Grafik Alanı (Boş)",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: theme.textSecondary.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
