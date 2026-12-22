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
import 'package:zero_smoke/core/theme/smoke_free_color_engine.dart';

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
class HealthOrbitMarker extends ConsumerStatefulWidget {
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
  ConsumerState<HealthOrbitMarker> createState() => _HealthOrbitMarkerState();
}

class _HealthOrbitMarkerState extends ConsumerState<HealthOrbitMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    // Very slow, smooth rotation animation (1 full turn every 25 seconds)
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  void _showMilestoneDetails(BuildContext context, double pct) {
    final int pctInt = (pct * 100).toInt().clamp(0, 100);
    final bool isComplete = pct >= 1.0;
    final Color statusColor = isComplete ? const Color(0xFF10B981) : widget.primaryColor;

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
                                isComplete ? Icons.check_rounded : widget.icon,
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
                                widget.milestone.getLocalizedTitle(ref.watch(localeProvider).languageCode),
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
                                  final String formattedTime = widget.milestone.getLocalizedTimeText(activeLang);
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
                      widget.milestone.getLocalizedDescription(ref.watch(localeProvider).languageCode),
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
  Widget build(BuildContext context) {
    final Duration duration = ref.watch(
      quitStatsProvider.select((asyncVal) => asyncVal.value?.duration ?? Duration.zero),
    );
    final double pct = widget.milestone.getProgress(duration);
    final int pctInt = (pct * 100).clamp(0, 100).toInt();
    final bool isComplete = pct >= 1.0;
    final String activeLang = ref.watch(localeProvider).languageCode;

    final Color statusColor = isComplete ? const Color(0xFF10B981) : widget.primaryColor;
    final String microLabel = isComplete
        ? '✓'
        : (activeLang == 'tr' ? '%$pctInt' : '$pctInt%');

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _showMilestoneDetails(context, pct);
      },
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
                  color: statusColor.withValues(alpha: 0.25),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Slowly rotating outer gauge ring isolated in RepaintBoundary
                RepaintBoundary(
                  child: RotationTransition(
                    turns: _rotationController,
                    child: CustomPaint(
                      size: const Size(50, 50),
                      painter: OrbitGaugePainter(
                        progress: isComplete ? 1.0 : pct,
                        accentColor: statusColor,
                        trackColor: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Stationary center icon
                Icon(
                  isComplete ? Icons.check_rounded : widget.icon,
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
          // Top-Center Evolution & Rank Pill (visual progression beyond color change)
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.42),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.18),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(currentRank.icon, size: 12, color: primaryColor),
                    const SizedBox(width: 5),
                    Text(
                      currentRank.getLocalizedTitle(activeLang).toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white.withValues(alpha: 0.92),
                        letterSpacing: 0.9,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Transform.translate(
                      offset: const Offset(-22, 0),
                      child: Icon(
                        Icons.touch_app_rounded,
                        color: primaryColor,
                        size: 19,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.60),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                          Shadow(
                            color: primaryColor.withValues(alpha: 0.70),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    Transform.translate(
                      offset: const Offset(6, 0),
                      child: BreathingNefesIcon(
                        primaryColor: primaryColor,
                        seconds: seconds,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  activeLang == 'tr' ? 'DETAY' : 'DETAILS',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: primaryColor.withValues(alpha: 0.75),
                    letterSpacing: 1.4,
                  ),
                ),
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
                  child: _buildMassive3DSecondsCounter(seconds, primaryColor, activeLang),
                ),
              ],
            ),
          ),

          if (showTopHour)
            Positioned(
              top: 63.0,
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
                      fontSize: 32,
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
                      fontSize: 10.5,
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
              bottom: 63.0,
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
                      fontSize: 32,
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
                      fontSize: 10.5,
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

    return Transform.translate(
      offset: const Offset(-10, 0),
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
                fontSize: 92,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: -1.5,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
                shadows: <Shadow>[
                  Shadow(
                    color: primaryColor.withValues(alpha: 0.45),
                    blurRadius: 18,
                  ),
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
                  color: Colors.white.withValues(alpha: 0.65),
                  letterSpacing: 2.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMassive3DSecondsCounter(int seconds, Color primaryColor, String activeLang) {
    final String secLabel = activeLang == 'tr' ? 'SANİYE' : 'SEC';
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Transform.translate(
          offset: const Offset(6, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                seconds.toString().padLeft(2, '0'),
                style: GoogleFonts.rajdhani(
                  fontSize: 64,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withValues(alpha: 0.88),
                  letterSpacing: -1.5,
                  height: 0.95,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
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

    // 2. Middle Segmented Progress Ring
    final double midRadiusBase = radius * 0.68;
    final double midStrokeWidth = radius * 0.20;
    const int totalSegments = 24;
    const double gapAngle = math.pi / 180 * 3.0;
    final double segmentAngle = (2 * math.pi / totalSegments) - gapAngle;

    final Paint midTrackPaint = Paint()
      ..color = trackColor.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = midStrokeWidth;

    final Paint midProgressPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = midStrokeWidth;

    for (int i = 0; i < totalSegments; i++) {
      final double currentStartAngle = startAngle + (i * (segmentAngle + gapAngle));
      if (clampedProgress > 0 && currentStartAngle < startAngle + sweepAngle - (segmentAngle / 2)) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: midRadiusBase),
          currentStartAngle,
          segmentAngle,
          false,
          midProgressPaint,
        );
      } else {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: midRadiusBase),
          currentStartAngle,
          segmentAngle,
          false,
          midTrackPaint,
        );
      }
    }

    // 3. Outer Dashed Ring / Ticks
    final double outerDashRadius = radius * 0.92;
    final double outerDashLength = radius * 0.08;
    const int totalOuterDashes = 36;

    final Paint outerDashTrackPaint = Paint()
      ..color = trackColor.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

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

    // 4. Glowing tip needle
    if (clampedProgress > 0) {
      final endAngle = startAngle + sweepAngle;
      final needleLength = radius * 0.25;
      final innerNeedlePos = Offset(
        center.dx + (midRadiusBase - needleLength / 2) * math.cos(endAngle),
        center.dy + (midRadiusBase - needleLength / 2) * math.sin(endAngle),
      );
      final outerNeedlePos = Offset(
        center.dx + (midRadiusBase + needleLength / 2) * math.cos(endAngle),
        center.dy + (midRadiusBase + needleLength / 2) * math.sin(endAngle),
      );

      final needleGlowPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
      canvas.drawLine(innerNeedlePos, outerNeedlePos, needleGlowPaint);

      final needlePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawLine(innerNeedlePos, outerNeedlePos, needlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant OrbitGaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.accentColor != accentColor;
  }
}
