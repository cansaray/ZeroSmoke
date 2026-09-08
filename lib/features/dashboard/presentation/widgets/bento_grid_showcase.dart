import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../domain/analytics_calculation_engine.dart';

/// Bento Grid Metric Showcase displaying 2x2 frosted glassmorphism cards.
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Row 1: Life Gained & Budget Saved
        Row(
          children: <Widget>[
            Expanded(
              child: _buildGlassCard(
                context: context,
                theme: theme,
                emoji: "⏳",
                title: "Life Gained",
                valueText: analyticsData.formattedLifeGained,
                valueColor: theme.accentColor,
                iconColor: theme.accentColor,
                icon: Icons.hourglass_top_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildGlassCard(
                context: context,
                theme: theme,
                emoji: "💰",
                title: "Budget Saved",
                valueText: analyticsData.formattedMoneySaved,
                valueColor: theme.textPrimary,
                iconColor: theme.accentColor,
                icon: Icons.account_balance_wallet_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Row 2: Free Time Gained & Tar Avoided
        Row(
          children: <Widget>[
            Expanded(
              child: _buildGlassCard(
                context: context,
                theme: theme,
                emoji: "⏱️",
                title: "Free Time Gained",
                valueText: analyticsData.formattedFreeTimeGained,
                valueColor: theme.accentColor,
                iconColor: theme.accentColor,
                icon: Icons.schedule_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildGlassCard(
                context: context,
                theme: theme,
                emoji: "🫁",
                title: "Tar Avoided",
                valueText: analyticsData.formattedTarAvoided,
                valueColor: theme.textSecondary,
                iconColor: theme.accentColor,
                icon: Icons.air_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGlassCard({
    required BuildContext context,
    required DayCycleTheme theme,
    required String emoji,
    required String title,
    required String valueText,
    required Color valueColor,
    required Color iconColor,
    required IconData icon,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: const BoxConstraints(minHeight: 110),
          decoration: BoxDecoration(
            color: theme.ambientColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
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
                children: <Widget>[
                  Text(
                    emoji,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: theme.textSecondary,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  Icon(
                    icon,
                    size: 16,
                    color: iconColor.withValues(alpha: 0.7),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  valueText,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: valueColor,
                    letterSpacing: -0.5,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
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
