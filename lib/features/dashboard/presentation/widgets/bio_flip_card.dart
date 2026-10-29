import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/core/theme/smoke_free_color_engine.dart';

import '../providers/stats_provider.dart';
import '../../models/health_milestone.dart';

/// Single-Sided Compact Biological Recovery Phase Card
class BioFlipCard extends ConsumerWidget {
  final HealthMilestone milestone;
  final double progress; // 0.0 to 1.0
  final VoidCallback? onShare;
  final VoidCallback? onTap;
  final bool isDashboardView;
  final double? height;

  const BioFlipCard({
    super.key,
    required this.milestone,
    required this.progress,
    this.onShare,
    this.onTap,
    this.isDashboardView = false,
    this.height,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double clampedProgress = progress.clamp(0.0, 1.0);
    final int percentInt = (clampedProgress * 100).toInt();
    final bool isCompleted = percentInt >= 100 || clampedProgress >= 1.0;
    final bool isInProgress = percentInt > 0 && percentInt < 100;

    final Color dynamicTimerColor = SmokeFreeColorEngine.getColorForDuration(
        ref.watch(quitStatsProvider).value?.duration ?? Duration.zero);

    // Neon Border, Glow, and Gauge Color Styling:
    // 1. Completed (100%): Emerald Green
    // 2. 0% Progress: Passive Gray
    // 3. In Progress (0% < progress < 100%): Dynamic Main Screen Timer Color
    final Color neonColor = isCompleted
        ? const Color(0xFF00FF87)
        : (isInProgress
            ? dynamicTimerColor
            : Colors.white.withValues(alpha: 0.22));

    final List<BoxShadow> glowShadows = (isCompleted || isInProgress)
        ? <BoxShadow>[
            BoxShadow(
              color: neonColor.withValues(alpha: 0.20),
              blurRadius: 16,
              spreadRadius: 1,
            ),
          ]
        : <BoxShadow>[];

    return Semantics(
      label: "${milestone.getLocalizedTitle(ref.watch(localeProvider).languageCode)}, ${milestone.timeText}, ilerleme: %$percentInt.",
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: glowShadows,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF121620).withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: neonColor.withValues(alpha: 0.45),
                width: 1.2,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1A1F2C).withValues(alpha: 0.92),
                  const Color(0xFF0D1017).withValues(alpha: 0.85),
                ],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Time Badge (Left) & Segmented Icon Gauge (Right)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Time Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: neonColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: neonColor.withValues(alpha: 0.35),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCompleted
                                ? Icons.check_circle_rounded
                                : (isInProgress ? Icons.bolt_rounded : Icons.lock_outline_rounded),
                            size: 13,
                            color: neonColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            milestone.getLocalizedTimeText(ref.watch(localeProvider).languageCode).toUpperCase(),
                            style: GoogleFonts.plusJakartaSans(
                              color: neonColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Top-Right Segmented Gauge with Optimal Scaled Percentage Ring
                    SizedBox(
                      width: 52,
                      height: 52,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(52, 52),
                            painter: BioGaugeRingPainter(
                              progress: clampedProgress,
                              activeColor: neonColor,
                              trackColor: Colors.white,
                            ),
                          ),
                          isInProgress
                              ? Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      ref.watch(localeProvider).languageCode == 'tr' ? "%$percentInt" : "$percentInt%",
                                      style: GoogleFonts.jetBrainsMono(
                                        color: neonColor,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ),
                                )
                              : Icon(
                                  milestone.icon,
                                  color: neonColor,
                                  size: 16,
                                ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Card Title
                Text(
                  milestone.getLocalizedTitle(ref.watch(localeProvider).languageCode),
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: isDashboardView ? 14.5 : 15.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),

                const SizedBox(height: 6),

                // Biological Description
                Text(
                  milestone.getLocalizedDescription(ref.watch(localeProvider).languageCode),
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 12.0,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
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

/// Segmented Gauge Painter matching the "Zaman Analizi" dial design!
class BioGaugeRingPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  BioGaugeRingPainter({
    required this.progress,
    required this.activeColor,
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
    final double innerRadius = radius * 0.50;

    final innerBgPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.60)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, innerRadius, innerBgPaint);

    final innerBorderGlowPaint = Paint()
      ..color = activeColor.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawCircle(center, innerRadius, innerBorderGlowPaint);

    final innerBorderPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, innerRadius, innerBorderPaint);

    // 2. Middle Segmented Progress Ring (24 Total Segments)
    final double midRadiusBase = radius * 0.70;
    final double midStrokeWidth = radius * 0.16;
    const int totalSegments = 24;
    const double gapAngle = math.pi / 180 * 3.0; // 3 degrees gap
    final double segmentAngle = (2 * math.pi / totalSegments) - gapAngle;

    final Paint midTrackPaint = Paint()
      ..color = trackColor.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = midStrokeWidth;

    final Paint midProgressPaint = Paint()
      ..color = activeColor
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

    // Grid lines over middle ring
    final Paint gridLinePaint = Paint()
      ..color = const Color(0xFF1E293B).withValues(alpha: 0.80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawCircle(center, midRadiusBase - midStrokeWidth / 4, gridLinePaint);
    canvas.drawCircle(center, midRadiusBase + midStrokeWidth / 4, gridLinePaint);

    // 3. Outer Dashed Ring / Ticks
    final double outerDashRadius = radius * 0.92;
    final double outerDashLength = radius * 0.08;
    const int totalOuterDashes = 36;

    final Paint outerDashTrackPaint = Paint()
      ..color = trackColor.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final Paint outerDashProgressPaint = Paint()
      ..color = activeColor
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

    // 4. Glowing Tip Needle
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
  bool shouldRepaint(covariant BioGaugeRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
