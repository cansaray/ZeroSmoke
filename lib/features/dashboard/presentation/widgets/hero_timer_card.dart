import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/features/dashboard/domain/models/gamification_rank.dart';
import 'package:zero_smoke/features/dashboard/models/health_milestone.dart';
import 'package:zero_smoke/features/dashboard/presentation/painters/dashboard_painters.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/dashboard_hero_widgets.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/full_precision_ticker_dialog.dart';

List<HealthMilestone> _getDynamicOrbitMilestones(Duration duration) {
  final all = HealthMilestone.defaultMilestones;
  int upcomingIndex = 0;
  for (int i = 0; i < all.length; i++) {
    if (all[i].getProgress(duration) < 1.0) {
      upcomingIndex = i;
      break;
    }
    upcomingIndex = i;
  }

  int start = math.max(0, upcomingIndex - 1);
  if (start + 4 > all.length) {
    start = math.max(0, all.length - 4);
  }

  return all.sublist(start, math.min(all.length, start + 4));
}

/// Health Orbit Marker Widget for displaying active milestones around the timer
class HealthOrbitMarker extends ConsumerWidget {
  final IconData icon;
  final HealthMilestone milestone;
  final Color primaryColor;

  const HealthOrbitMarker({
    super.key,
    required this.icon,
    required this.milestone,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveMetrics = ref.watch(quitStatsProvider).value;
    final Duration duration = liveMetrics?.duration ?? Duration.zero;
    final double pct = milestone.getProgress(duration);
    final int pctInt = (pct * 100).toInt();
    final bool isComplete = pct >= 1.0;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: isComplete
              ? const Color(0xFF10B981).withOpacity(0.22)
              : Colors.black.withOpacity(0.55),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isComplete ? const Color(0xFF10B981) : primaryColor.withOpacity(0.5),
            width: isComplete ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isComplete
                  ? const Color(0xFF10B981).withOpacity(0.35)
                  : primaryColor.withOpacity(0.15),
              blurRadius: isComplete ? 8 : 4,
              spreadRadius: isComplete ? 1 : 0,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isComplete ? Icons.check_circle_rounded : icon,
              size: 11,
              color: isComplete ? const Color(0xFF10B981) : primaryColor,
            ),
            const SizedBox(width: 3),
            Text(
              isComplete ? "%100 ✓" : "%$pctInt",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: isComplete ? const Color(0xFF10B981) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Master Hero Timer Widget with Full-Width Focal Time Display & Orbiting Markers
class HeroTimerCard extends ConsumerWidget {
  final QuitStats metrics;
  final GamificationRank currentRank;
  final double progressValue;
  final VoidCallback? onLongPress;

  const HeroTimerCard({
    super.key,
    required this.metrics,
    required this.currentRank,
    required this.progressValue,
    this.onLongPress,
  });

  void _showDetailedTimerSheet(BuildContext context, WidgetRef ref) {
    final stats = ref.read(quitStatsProvider).value;
    final DateTime startDate = stats?.startDate ?? DateTime.now();
    FullPrecisionTickerDialog.show(context, startDate);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Color pageColor = currentRank.primaryColor;

    return Semantics(
      label: "Sigarasız Geçen Süre: ${metrics.days} gün",
      hint: "Detaylı kronometreyi açmak için dokunun",
      button: true,
      child: GestureDetector(
        onLongPress: () {
          HapticFeedback.mediumImpact();
          if (onLongPress != null) onLongPress!();
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.transparent,
          ),
          child: Consumer(
          builder: (context, ref, child) {
            final QuitStats? liveMetrics = ref.watch(quitStatsProvider).value;
            final Duration liveDuration = liveMetrics?.duration ?? metrics.duration;
            final int seconds = liveDuration.inSeconds % 60;

            final int totalDays = liveDuration.inDays;
            final int years = totalDays ~/ 365;
            final int remDaysAfterYears = totalDays % 365;
            final int months = remDaysAfterYears ~/ 30;
            final int remDaysAfterMonths = remDaysAfterYears % 30;
            final int weeks = remDaysAfterMonths ~/ 7;
            final int days = remDaysAfterMonths % 7;
            final int hours = liveDuration.inHours % 24;
            final int minutes = liveDuration.inMinutes % 60;

            return _buildFocusModePage(
              context: context,
              ref: ref,
              years: years,
              months: months,
              weeks: weeks,
              days: days,
              hours: hours,
              minutes: minutes,
              seconds: seconds,
              primaryColor: pageColor,
              progressValue: progressValue,
              liveDuration: liveDuration,
            );
          },
        ),
      ),
    ),
  );
  }

  Widget _buildFocusModePage({
    required BuildContext context,
    required WidgetRef ref,
    required int years,
    required int months,
    required int weeks,
    required int days,
    required int hours,
    required int minutes,
    required int seconds,
    required Color primaryColor,
    required double progressValue,
    required Duration liveDuration,
  }) {
    final List<int> rawValues = [years, months, weeks, days, hours, minutes];
    final List<String> unitLabels = ['YIL', 'AY', 'HAFTA', 'GÜN', 'SAAT', 'DAKİKA'];

    int apexIndex = 5;
    for (int i = 0; i < rawValues.length; i++) {
      if (rawValues[i] > 0) {
        apexIndex = i;
        break;
      }
    }
    final String apexUnit = unitLabels[apexIndex];

    bool showTopHour = apexIndex < 4;
    bool showBottomMinute = apexIndex < 5;

    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        _showDetailedTimerSheet(context, ref);
      },
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: EclipseRingPainter(
                  ringColor: primaryColor,
                  backgroundColor: const Color(0xFF131B26),
                  progressValue: progressValue,
                ),
              ),
            ),
          ),
          OrbitalStarWidget(primaryColor: primaryColor),

          Align(
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Transform.translate(
                  offset: const Offset(-36, 0),
                  child: Icon(
                    Icons.touch_app_rounded,
                    color: primaryColor,
                    size: 20,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.60),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                      Shadow(
                        color: primaryColor.withOpacity(0.70),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                BreathingNefesIcon(primaryColor: primaryColor),
              ],
            ),
          ),

          Center(
            child: Row(
              children: [
                Expanded(
                  flex: 11,
                  child: Center(
                    child: _buildFocusModeLeft(
                      years: years,
                      months: months,
                      weeks: weeks,
                      days: days,
                      hours: hours,
                      minutes: minutes,
                      primaryColor: primaryColor,
                      apexUnit: apexUnit,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  flex: 9,
                  child: _buildMassive3DSecondsCounter(seconds, primaryColor),
                ),
              ],
            ),
          ),

          if (showTopHour)
            Positioned(
              top: 38.0,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        hours.toString().padLeft(2, '0'),
                        style: GoogleFonts.rajdhani(
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                          shadows: [
                            Shadow(color: primaryColor.withOpacity(0.5), blurRadius: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "SAAT",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: Colors.white.withOpacity(0.5),
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (showBottomMinute)
            Positioned(
              bottom: 38.0,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        minutes.toString().padLeft(2, '0'),
                        style: GoogleFonts.rajdhani(
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                          shadows: [
                            Shadow(color: primaryColor.withOpacity(0.5), blurRadius: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "DAKİKA",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: Colors.white.withOpacity(0.5),
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          Builder(
            builder: (context) {
              final activeMilestones = _getDynamicOrbitMilestones(liveDuration);
              return Stack(
                children: [
                  if (activeMilestones.isNotEmpty)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: HealthOrbitMarker(
                        icon: activeMilestones[0].icon,
                        milestone: activeMilestones[0],
                        primaryColor: primaryColor,
                      ),
                    ),
                  if (activeMilestones.length > 1)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: HealthOrbitMarker(
                        icon: activeMilestones[1].icon,
                        milestone: activeMilestones[1],
                        primaryColor: primaryColor,
                      ),
                    ),
                  if (activeMilestones.length > 2)
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: HealthOrbitMarker(
                        icon: activeMilestones[2].icon,
                        milestone: activeMilestones[2],
                        primaryColor: primaryColor,
                      ),
                    ),
                  if (activeMilestones.length > 3)
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: HealthOrbitMarker(
                        icon: activeMilestones[3].icon,
                        milestone: activeMilestones[3],
                        primaryColor: primaryColor,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFocusModeLeft({
    required int years,
    required int months,
    required int weeks,
    required int days,
    required int hours,
    required int minutes,
    required Color primaryColor,
    required String apexUnit,
  }) {
    final List<int> rawValues = [years, months, weeks, days, hours, minutes];

    int apexIndex = 5;
    for (int i = 0; i < rawValues.length; i++) {
      if (rawValues[i] > 0) {
        apexIndex = i;
        break;
      }
    }

    final int apexValue = rawValues[apexIndex];

    double unitFontSize;
    switch (apexUnit.toUpperCase()) {
      case 'YIL':
      case 'AY':
        unitFontSize = 32.0;
        break;
      case 'GÜN':
        unitFontSize = 28.0;
        break;
      case 'HAFTA':
      case 'SAAT':
        unitFontSize = 24.0;
        break;
      default:
        unitFontSize = 20.0;
        break;
    }

    return Transform.translate(
      offset: const Offset(-24, 0),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '$apexValue',
              textAlign: TextAlign.center,
              style: GoogleFonts.rajdhani(
                fontSize: 84,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: -1.0,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
            const SizedBox(width: 4),
            RotatedBox(
              quarterTurns: 3,
              child: Text(
                apexUnit.toUpperCase(),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: unitFontSize,
                  fontWeight: FontWeight.w900,
                  color: Colors.white.withOpacity(0.35),
                  letterSpacing: 2.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMassive3DSecondsCounter(int seconds, Color primaryColor) {
    return Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Transform.translate(
          offset: const Offset(18, 0),
          child: Text(
            seconds.toString().padLeft(2, '0'),
            style: GoogleFonts.rajdhani(
              fontSize: 126,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -3,
            ),
          ),
        ),
      ),
    );
  }
}
