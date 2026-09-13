import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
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
    const Color accentColor = Color(0xFF38BDF8);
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
                accentColor: accentColor,
                iconData: Icons.account_balance_wallet_rounded,
                title: "Geçmiş Bilanço",
                valueWidget: Text(
                  analyticsData.formattedHistoricalExpenditure.isEmpty
                      ? "474.500,00 ₺"
                      : analyticsData.formattedHistoricalExpenditure,
                  maxLines: 1,
                  softWrap: false,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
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
                accentColor: accentColor,
                iconData: Icons.speed_rounded,
                title: "Nikotin Yükü",
                valueWidget: Text(
                  "${willpowerData.packYears.toStringAsFixed(1)} Paket/Yıl",
                  maxLines: 1,
                  softWrap: false,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                subBadge: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.3),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    willpowerData.exposureCategory.isNotEmpty
                        ? willpowerData.exposureCategory
                        : "Yüksek Maruziyet",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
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
                accentColor: accentColor,
                iconData: Icons.shield_rounded,
                title: "Kriz Kontrolü",
                valueWidget: Text(
                  "Engellenen: ${willpowerData.totalCrisesResisted} • Şiddet: ${willpowerData.averageResistedIntensity.toStringAsFixed(1)}/10",
                  maxLines: 1,
                  softWrap: false,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildBentoCard(
                context: context,
                accentColor: accentColor,
                iconData: Icons.workspace_premium_rounded,
                title: "İrade Performansı",
                valueWidget: Text(
                  "${willpowerData.willpowerScore} Puan • ${willpowerData.resilienceTier}",
                  maxLines: 1,
                  softWrap: false,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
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
    required Color accentColor,
    required IconData iconData,
    required String title,
    required Widget valueWidget,
    Widget? subBadge,
  }) {
    final Color cardBg = Colors.white.withValues(alpha: 0.05);
    final Color borderColor = Colors.white.withValues(alpha: 0.1);
    final Color iconColor = accentColor;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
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
              // Header Row: Icon + Title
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
                          color: Colors.white70,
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
    const Color accentColor = Color(0xFF38BDF8);

    final List<_SavingsStep> steps = <_SavingsStep>[
      _SavingsStep(
        periodLabel: "1 Ay",
        amountStr: analyticsData.formattedFutureSavings30Days,
      ),
      _SavingsStep(
        periodLabel: "6 Ay",
        amountStr: analyticsData.formattedFutureSavings6Months,
      ),
      _SavingsStep(
        periodLabel: "1 Yıl",
        amountStr: analyticsData.formattedFutureSavings1Year,
      ),
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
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
                          color: accentColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.auto_graph_rounded,
                          color: accentColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "Dumansız Gelecek Projeksiyonu",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Horizontal Progress Line with Steps
              Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Positioned(
                    left: 24,
                    right: 24,
                    top: 20,
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: accentColor.withValues(alpha: 0.5),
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
                          Container(
                            width: 42,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.05),
                              border: Border.all(
                                color: accentColor,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                step.periodLabel,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: accentColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          Text(
                            step.amountStr,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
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
    const Color accentColor = Color(0xFF38BDF8);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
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
                  color: accentColor.withValues(alpha: 0.15),
                ),
                child: const Icon(
                  Icons.stars_rounded,
                  size: 18,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      height: 1.4,
                      color: Colors.white70,
                    ),
                    children: <TextSpan>[
                      const TextSpan(
                        text: "Geçmişte tütüne yaklaşık ",
                      ),
                      TextSpan(
                        text: analyticsData.formattedHistoricalExpenditure,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontFeatures: <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      const TextSpan(
                        text: " harcadınız. Artık bu para geleceğinize akıyor!",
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
