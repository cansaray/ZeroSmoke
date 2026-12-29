import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/localization/dynamic_translations.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/features/dashboard/domain/models/gamification_rank.dart';
import 'package:zero_smoke/features/dashboard/models/health_milestone.dart';
import 'package:zero_smoke/features/dashboard/presentation/painters/dashboard_painters.dart';
import 'package:zero_smoke/features/dashboard/presentation/providers/stats_provider.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/dashboard_hero_widgets.dart';
import 'package:zero_smoke/features/dashboard/presentation/widgets/full_precision_ticker_dialog.dart';
import 'package:zero_smoke/core/services/new_year_2027_service.dart';
import 'package:zero_smoke/core/theme/smoke_free_color_engine.dart';
import 'package:zero_smoke/core/widgets/santa_hat_badge.dart';

List<HealthMilestone> _getDynamicOrbitMilestones(Duration duration) {
  final all = HealthMilestone.defaultMilestones;

  // Filter all milestones that are not yet 100% completed
  final uncompleted = all.where((m) => m.getProgress(duration) < 1.0).toList();

  // If there are at least 4 uncompleted milestones, return the first 4 active ones
  if (uncompleted.length >= 4) {
    return uncompleted.sublist(0, 4);
  }

  // If fewer than 4 uncompleted remain, fill with the most recent completed ones
  if (uncompleted.isNotEmpty) {
    final completed = all.where((m) => m.getProgress(duration) >= 1.0).toList();
    final neededFromCompleted = 4 - uncompleted.length;
    final recentCompleted = completed.length >= neededFromCompleted
        ? completed.sublist(completed.length - neededFromCompleted)
        : completed;
    return [...recentCompleted, ...uncompleted];
  }

  // If all milestones are 100% completed, show the final 4 milestones
  return all.sublist(math.max(0, all.length - 4));
}

/// Health Orbit Marker Widget for displaying active milestones around the timer
/// Uses a stationary 12-o'clock clockwise progressive ring (zero idle animation overhead).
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

  void _showMilestoneDetails(BuildContext context, WidgetRef ref, double pct) {
    final int pctInt = (pct * 100).toInt().clamp(0, 100);
    final bool isComplete = pct >= 1.0;
    final Color statusColor = isComplete ? const Color(0xFF10B981) : primaryColor;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              decoration: BoxDecoration(
                color: const Color(0xFF0B0E14).withValues(alpha: 0.95),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withValues(alpha: 0.12),
                    width: 1,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: 56,
                          height: 56,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(56, 56),
                                painter: OrbitGaugePainter(
                                  progress: isComplete ? 1.0 : pct,
                                  accentColor: statusColor,
                                  trackColor: Colors.white,
                                ),
                              ),
                              Icon(
                                isComplete ? Icons.check_rounded : icon,
                                size: 20,
                                color: statusColor,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                milestone.getLocalizedTitle(ref.watch(localeProvider).languageCode),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Builder(
                                builder: (context) {
                                  final String activeLang = ref.watch(localeProvider).languageCode;
                                  final String formattedTime = milestone.getLocalizedTimeText(activeLang);
                                  return Text(
                                    DynamicTranslations.get(
                                      activeLang,
                                      'target_duration',
                                      params: {'timeText': formattedTime},
                                    ),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white60,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.5),
                              width: 1,
                            ),
                          ),
                          child: Builder(
                            builder: (context) {
                              final String activeLang = ref.watch(localeProvider).languageCode;
                              final String formattedPct = isComplete
                                  ? (activeLang == 'tr' ? "%100 ✓" : "100% ✓")
                                  : (activeLang == 'tr' ? "%$pctInt" : "$pctInt%");
                              return Text(
                                formattedPct,
                                style: GoogleFonts.rajdhani(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: statusColor,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      milestone.getLocalizedDescription(ref.watch(localeProvider).languageCode),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Duration duration = ref.watch(
      quitStatsProvider.select((asyncVal) => asyncVal.value?.duration ?? Duration.zero),
    );
    final double pct = milestone.getProgress(duration);
    final int pctInt = (pct * 100).clamp(0, 100).toInt();
    final bool isComplete = pct >= 1.0;
    final bool isIdle = pctInt == 0 && !isComplete;
    final String activeLang = ref.watch(localeProvider).languageCode;

    final Color statusColor = isComplete ? const Color(0xFF10B981) : primaryColor;
    final String microLabel = isComplete
        ? '✓'
        : (activeLang == 'tr' ? '%$pctInt' : '$pctInt%');

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _showMilestoneDetails(context, ref, pct);
      },
      child: Opacity(
        opacity: isIdle ? 0.68 : 1.0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withValues(alpha: isIdle ? 0.10 : 0.26),
                    blurRadius: isIdle ? 6 : 12,
                    spreadRadius: isIdle ? 0 : 1,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Stationary 12-o'clock clockwise progressive ring
                  RepaintBoundary(
                    child: CustomPaint(
                      size: const Size(50, 50),
                      painter: OrbitGaugePainter(
                        progress: isComplete ? 1.0 : pct,
                        accentColor: statusColor,
                        trackColor: Colors.white,
                      ),
                    ),
                  ),
                  Icon(
                    isComplete ? Icons.check_rounded : icon,
                    size: 16,
                    color: statusColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: statusColor.withValues(alpha: 0.35),
                  width: 0.7,
                ),
              ),
              child: Text(
                microLabel,
                style: GoogleFonts.rajdhani(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: statusColor,
                  height: 1.1,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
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

            final Color dynamicTimerColor = SmokeFreeColorEngine.getColorForDuration(liveDuration);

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
              primaryColor: dynamicTimerColor,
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
    final String activeLang = ref.watch(localeProvider).languageCode;
    final List<int> rawValues = [years, months, weeks, days, hours, minutes];
    final List<String> unitLabels = [
      DynamicTranslations.get(activeLang, (years == 0 || years == 1) ? 'unit_year' : 'unit_year_plural'),
      DynamicTranslations.get(activeLang, (months == 0 || months == 1) ? 'unit_month' : 'unit_month_plural'),
      DynamicTranslations.get(activeLang, (weeks == 0 || weeks == 1) ? 'unit_week' : 'unit_week_plural'),
      DynamicTranslations.get(activeLang, (days == 0 || days == 1) ? 'unit_day' : 'unit_day_plural'),
      DynamicTranslations.get(activeLang, (hours == 0 || hours == 1) ? 'unit_hour' : 'unit_hour_plural'),
      DynamicTranslations.get(activeLang, (minutes == 0 || minutes == 1) ? 'unit_minute' : 'unit_minute_plural'),
    ];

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
                  currentSecond: seconds,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Builder(
              builder: (BuildContext context) {
                final bool isNewYear = NewYear2027Service.isNewYearWindow();
                final bool bothVerticalUnits = showTopHour && showBottomMinute;
                final bool anyVerticalUnit = showTopHour || showBottomMinute;
                final double medallionSize = bothVerticalUnits
                    ? 34.0
                    : (anyVerticalUnit ? 40.0 : 48.0);
                final double iconSize = bothVerticalUnits
                    ? 18.0
                    : (anyVerticalUnit ? 22.0 : 28.0);
                final double detailGap = bothVerticalUnits
                    ? 2.0
                    : (anyVerticalUnit ? 3.0 : 5.0);
                final double detailFontSize = bothVerticalUnits ? 7.2 : 8.5;
                final double detailChevronSize = bothVerticalUnits ? 9.5 : 11.0;

                final Widget centerEmblem = isNewYear
                    ? ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (Rect bounds) => const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: <double>[0.0, 0.35, 1.0],
                          colors: <Color>[
                            Color(0xFFFFFFFF),
                            Color(0xFFEAF6FF),
                            Color(0xFFF5C563),
                          ],
                        ).createShader(bounds),
                        child: BreathingNefesIcon(
                          primaryColor: Colors.white,
                          seconds: seconds,
                          size: iconSize,
                        ),
                      )
                    : BreathingNefesIcon(
                        primaryColor: primaryColor,
                        seconds: seconds,
                        size: iconSize,
                      );

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: medallionSize,
                      height: medallionSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: <Color>[
                            (isNewYear ? NewYear2027Service.champagneGold : primaryColor)
                                .withValues(alpha: 0.16),
                            Colors.white.withValues(alpha: 0.03),
                          ],
                        ),
                        border: Border.all(
                          color: (isNewYear ? NewYear2027Service.champagneGold : primaryColor)
                              .withValues(alpha: isNewYear ? 0.38 : 0.28),
                          width: 1.0,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: (isNewYear ? NewYear2027Service.champagneGold : primaryColor)
                                .withValues(alpha: 0.18),
                            blurRadius: bothVerticalUnits ? 10 : 14,
                          ),
                        ],
                      ),
                      child: Center(child: centerEmblem),
                    ),
                    SizedBox(height: detailGap),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          activeLang == 'tr' ? 'DETAY' : 'DETAILS',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: detailFontSize,
                            fontWeight: FontWeight.w800,
                            color: (isNewYear
                                    ? const Color(0xFFFFE59E)
                                    : primaryColor)
                                .withValues(alpha: 0.80),
                            letterSpacing: bothVerticalUnits ? 1.1 : 1.5,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: detailChevronSize,
                          color: (isNewYear
                                  ? const Color(0xFFFFE59E)
                                  : primaryColor)
                              .withValues(alpha: 0.72),
                        ),
                      ],
                    ),
                  ],
                );
              },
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
                  child: _buildMassive3DSecondsCounter(seconds, primaryColor, activeLang),
                ),
              ],
            ),
          ),

          if (showTopHour)
            Positioned(
              top: 56.0,
              left: 0,
              right: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    hours.toString().padLeft(2, '0'),
                    style: GoogleFonts.rajdhani(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.0,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                      shadows: [
                        Shadow(color: primaryColor.withValues(alpha: 0.5), blurRadius: 10),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DynamicTranslations.get(activeLang, (hours == 0 || hours == 1) ? 'unit_hour' : 'unit_hour_plural'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.0,
                      fontWeight: FontWeight.w900,
                      color: Colors.white.withValues(alpha: 0.5),
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
              ),
            ),

          if (showBottomMinute)
            Positioned(
              bottom: 56.0,
              left: 0,
              right: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    minutes.toString().padLeft(2, '0'),
                    style: GoogleFonts.rajdhani(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.0,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                      shadows: [
                        Shadow(color: primaryColor.withValues(alpha: 0.5), blurRadius: 10),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DynamicTranslations.get(activeLang, (minutes == 0 || minutes == 1) ? 'unit_minute' : 'unit_minute_plural'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.0,
                      fontWeight: FontWeight.w900,
                      color: Colors.white.withValues(alpha: 0.5),
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
              ),
            ),

          Builder(
            builder: (context) {
              final activeMilestones = _getDynamicOrbitMilestones(liveDuration);
              if (activeMilestones.isEmpty) return const SizedBox.shrink();

              // 4 Outward Corner Anchor Alignments (TL, TR, BL, BR)
              const List<Alignment> cornerAlignments = [
                Alignment.topLeft,
                Alignment.topRight,
                Alignment.bottomLeft,
                Alignment.bottomRight,
              ];

              return LayoutBuilder(
                builder: (context, constraints) {
                  final orbitRadius = math.min(constraints.maxWidth, constraints.maxHeight) / 2 - 28;

                  return Stack(
                    children: [
                      // Orbital Connectors
                      Positioned.fill(
                        child: CustomPaint(
                          painter: SatelliteOrbitPainter(
                            radius: orbitRadius,
                            color: primaryColor,
                            cornerCount: activeMilestones.length,
                          ),
                        ),
                      ),

                      // 4 Outward Independent Corner Anchors (Guaranteed No Overlap!)
                      for (int i = 0; i < activeMilestones.length && i < 4; i++)
                        Align(
                          alignment: cornerAlignments[i],
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: HealthOrbitMarker(
                              icon: activeMilestones[i].icon,
                              milestone: activeMilestones[i],
                              primaryColor: primaryColor,
                            ),
                          ),
                        ),
                    ],
                  );
                },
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
    if (apexUnit.length <= 3) {
      unitFontSize = 28.0;
    } else if (apexUnit.length <= 5) {
      unitFontSize = 24.0;
    } else {
      unitFontSize = 20.0;
    }

    final bool isNewYear = NewYear2027Service.isNewYearWindow();

    final Text apexDigitText = Text(
      '$apexValue',
      textAlign: TextAlign.center,
      style: GoogleFonts.rajdhani(
        fontSize: 92,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        letterSpacing: -1.5,
        height: 0.95,
        fontFeatures: const <FontFeature>[
          FontFeature.tabularFigures(),
        ],
        shadows: <Shadow>[
          Shadow(
            color: isNewYear
                ? const Color(0xFFEAF6FF).withValues(alpha: 0.55)
                : primaryColor.withValues(alpha: 0.45),
            blurRadius: isNewYear ? 14 : 18,
            offset: isNewYear ? const Offset(0, -1.5) : Offset.zero,
          ),
          if (isNewYear)
            Shadow(
              color: NewYear2027Service.champagneGold.withValues(alpha: 0.50),
              blurRadius: 22,
              offset: const Offset(0, 3),
            ),
        ],
      ),
    );

    final Widget styledApexDigit = isNewYear
        ? Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              // Frosted snow-cap top fading into warm Champagne Gold
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (Rect bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: <double>[0.0, 0.30, 0.58, 1.0],
                  colors: <Color>[
                    Color(0xFFFFFFFF),
                    Color(0xFFEAF6FF),
                    Color(0xFFFFE59E),
                    Color(0xFFF5C563),
                  ],
                ).createShader(bounds),
                child: apexDigitText,
              ),
              // Festive Santa hat perched on top-right of the primary counter digit
              const Positioned(
                top: -16,
                right: -12,
                child: SantaHatBadge(size: 38, rotationRadians: 0.28),
              ),
            ],
          )
        : apexDigitText;

    return Transform.translate(
      offset: const Offset(-10, 0),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Padding(
          padding: isNewYear
              ? const EdgeInsets.only(top: 16, right: 12)
              : EdgeInsets.zero,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              styledApexDigit,
              const SizedBox(width: 4),
              RotatedBox(
                quarterTurns: 3,
                child: Text(
                  apexUnit.toUpperCase(),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: unitFontSize,
                    fontWeight: FontWeight.w900,
                    color: isNewYear
                        ? const Color(0xFFFFE59E).withValues(alpha: 0.78)
                        : Colors.white.withValues(alpha: 0.65),
                    letterSpacing: 2.0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMassive3DSecondsCounter(int seconds, Color primaryColor, String activeLang) {
    final String secLabel = activeLang == 'tr' ? 'SANİYE' : 'SEC';
    final bool isNewYear = NewYear2027Service.isNewYearWindow();

    final Text secText = Text(
      seconds.toString().padLeft(2, '0'),
      style: GoogleFonts.rajdhani(
        fontSize: 64,
        fontWeight: FontWeight.w800,
        color: Colors.white.withValues(alpha: 0.90),
        letterSpacing: -1.5,
        height: 0.95,
        fontFeatures: const <FontFeature>[
          FontFeature.tabularFigures(),
        ],
        shadows: isNewYear
            ? <Shadow>[
                Shadow(
                  color: const Color(0xFFEAF6FF).withValues(alpha: 0.45),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
    );

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Transform.translate(
          offset: const Offset(6, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (isNewYear)
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (Rect bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: <double>[0.0, 0.35, 1.0],
                    colors: <Color>[
                      Color(0xFFFFFFFF),
                      Color(0xFFEAF6FF),
                      Color(0xFFF5C563),
                    ],
                  ).createShader(bounds),
                  child: secText,
                )
              else
                secText,
              const SizedBox(height: 2),
              Text(
                secLabel,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: primaryColor.withValues(alpha: 0.85),
                  letterSpacing: 1.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SatelliteOrbitPainter extends CustomPainter {
  final double radius;
  final Color color;
  final int cornerCount;

  SatelliteOrbitPainter({
    required this.radius,
    required this.color,
    required this.cornerCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 1. Primary Clean Planetary Orbit Ring
    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final ringGlowPaint = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

    canvas.drawCircle(center, radius, ringGlowPaint);
    canvas.drawCircle(center, radius, ringPaint);

    // Diagonal corner angles: TL (-135°), TR (-45°), BL (135°), BR (45°)
    const diagonalAngles = [
      -3 * math.pi / 4,
      -math.pi / 4,
      3 * math.pi / 4,
      math.pi / 4,
    ];

    final rayPaint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final arcPaint = Paint()
      ..color = color.withValues(alpha: 0.60)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final dotPaint = Paint()
      ..color = color.withValues(alpha: 0.90)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < cornerCount && i < 4; i++) {
      final angle = diagonalAngles[i];

      // Draw subtle orbital arc along the ring
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        angle - (math.pi / 12),
        math.pi / 6,
        false,
        arcPaint,
      );

      final innerAnchor = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      final rayEnd = Offset(
        center.dx + (radius + 24) * math.cos(angle),
        center.dy + (radius + 24) * math.sin(angle),
      );

      // Ray pointing towards corner
      canvas.drawLine(innerAnchor, rayEnd, rayPaint);

      // Node anchor dot on the primary orbit ring
      canvas.drawCircle(innerAnchor, 2.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant SatelliteOrbitPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.color != color ||
        oldDelegate.cornerCount != cornerCount;
  }
}

class OrbitGaugePainter extends CustomPainter {
  final double progress;
  final Color accentColor;
  final Color trackColor;

  OrbitGaugePainter({
    required this.progress,
    required this.accentColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    if (radius <= 0) return;

    final clampedProgress = progress.clamp(0.0, 1.0);
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * clampedProgress;

    // 1. Inner Circle Background & Glow
    final double innerRadius = radius * 0.45;

    final innerBgPaint = Paint()
      ..color = const Color(0xFF0B0E14).withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, innerRadius, innerBgPaint);

    final innerBorderGlowPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawCircle(center, innerRadius, innerBorderGlowPaint);

    final innerBorderPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, innerRadius, innerBorderPaint);

    // 2. Crisp Clockwise Progressive Ring (12 o'clock start, Apple Watch style)
    final double ringRadius = radius * 0.78;
    final double ringStroke = radius * 0.15;
    final Rect ringRect = Rect.fromCircle(center: center, radius: ringRadius);

    final Paint trackPaint = Paint()
      ..color = trackColor.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringStroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, ringRadius, trackPaint);

    if (clampedProgress > 0.005) {
      final double visibleSweep = math.max(sweepAngle, 0.14);
      final Paint glowArcPaint = Paint()
        ..color = accentColor.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringStroke + 2.2
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
      canvas.drawArc(ringRect, startAngle, visibleSweep, false, glowArcPaint);

      final Paint progressArcPaint = Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringStroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(ringRect, startAngle, visibleSweep, false, progressArcPaint);

      // Leading tip bright dot when actively filling (< 100%)
      if (clampedProgress < 0.995) {
        final double tipAngle = startAngle + visibleSweep;
        final Offset tipOffset = Offset(
          center.dx + ringRadius * math.cos(tipAngle),
          center.dy + ringRadius * math.sin(tipAngle),
        );
        canvas.drawCircle(tipOffset, ringStroke * 0.45, Paint()..color = Colors.white);
      }
    }

    // 3. Subtle Outer Tick Rim
    final double outerDashRadius = radius * 0.94;
    final double outerDashLength = radius * 0.05;
    const int totalOuterDashes = 24;

    final Paint outerDashTrackPaint = Paint()
      ..color = trackColor.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    final Paint outerDashProgressPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (int i = 0; i < totalOuterDashes; i++) {
      final double angle = startAngle + (i * (2 * math.pi / totalOuterDashes));
      final double startX = center.dx + (outerDashRadius - outerDashLength) * math.cos(angle);
      final double startY = center.dy + (outerDashRadius - outerDashLength) * math.sin(angle);
      final double endX = center.dx + outerDashRadius * math.cos(angle);
      final double endY = center.dy + outerDashRadius * math.sin(angle);

      double normalizedAngle = angle;
      if (normalizedAngle < startAngle) {
        normalizedAngle += 2 * math.pi;
      }

      if (clampedProgress > 0 && (normalizedAngle - startAngle) <= sweepAngle) {
        canvas.drawLine(Offset(startX, startY), Offset(endX, endY), outerDashProgressPaint);
      } else {
        canvas.drawLine(Offset(startX, startY), Offset(endX, endY), outerDashTrackPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant OrbitGaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.accentColor != accentColor;
  }
}
