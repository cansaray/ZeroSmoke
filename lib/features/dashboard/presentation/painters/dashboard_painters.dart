import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Single Pulsing Ring Painter for Zen Focus Mode
class PulsingRingPainter extends CustomPainter {
  final double animationValue;
  final Color primaryColor;

  PulsingRingPainter({
    required this.animationValue,
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) * 0.48;

    if (maxRadius <= 0) return;

    final currentRadius = maxRadius * (0.85 + 0.15 * animationValue);
    final opacity = (1.0 - animationValue).clamp(0.0, 1.0);

    final paint = Paint()
      ..color = primaryColor.withValues(alpha: opacity * 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(center, currentRadius, paint);
  }

  @override
  bool shouldRepaint(covariant PulsingRingPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.primaryColor != primaryColor;
  }
}

/// Dynamic Eclipse Ring Painter for the central timer dial (Segmented Gauge Dial)
class EclipseRingPainter extends CustomPainter {
  final Color ringColor;
  final Color backgroundColor;
  final double progressValue;
  final int currentSecond;

  EclipseRingPainter({
    required this.ringColor,
    required this.backgroundColor,
    required this.progressValue,
    this.currentSecond = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.44;

    if (radius <= 0) return;

    final clampedProgress = progressValue.clamp(0.0, 1.0);
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * clampedProgress;

    // 1. Inner Circle Background & Glow Border
    final double innerRadius = radius * 0.82;

    final bgPaint = Paint()
      ..color = backgroundColor.withValues(alpha: 0.88)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, innerRadius, bgPaint);

    final innerBorderGlowPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawCircle(center, innerRadius, innerBorderGlowPaint);

    final innerBorderPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, innerRadius, innerBorderPaint);

    // 2. Middle Segmented Progress Ring (36 Precision Segments)
    final double midRadiusBase = radius * 0.90;
    const double midStrokeWidth = 7.0;
    const int totalSegments = 36;
    const double gapAngle = math.pi / 180 * 2.5; // 2.5 degrees gap
    final double segmentAngle = (2 * math.pi / totalSegments) - gapAngle;

    final Paint midTrackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = midStrokeWidth;

    final Paint midProgressPaint = Paint()
      ..color = ringColor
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

    // Concentric Grid Lines over Middle Ring
    final Paint gridLinePaint = Paint()
      ..color = const Color(0xFF1E293B).withValues(alpha: 0.70)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawCircle(center, midRadiusBase - midStrokeWidth / 2, gridLinePaint);
    canvas.drawCircle(center, midRadiusBase + midStrokeWidth / 2, gridLinePaint);

    // 3. Outer Ring - 60 Second Chip Dots (Replacing vertical dashes/ticks)
    final double outerDotRadius = radius;
    const int totalDots = 60;
    final int activeSecond = (currentSecond % 60 + 60) % 60;

    for (int i = 0; i < totalDots; i++) {
      final double angle = startAngle + (i * (2 * math.pi / totalDots));
      final double dotX = center.dx + outerDotRadius * math.cos(angle);
      final double dotY = center.dy + outerDotRadius * math.sin(angle);
      final Offset dotCenter = Offset(dotX, dotY);

      final bool isCurrentSecond = (i == activeSecond);
      final bool isPastSecond = (i < activeSecond);
      final bool isMajorDot = (i % 5 == 0);

      if (isCurrentSecond) {
        // Active dot for current second - changes color with glowing aura
        final Paint activeGlowPaint = Paint()
          ..color = ringColor.withValues(alpha: 0.90)
          ..style = PaintingStyle.fill
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);
        canvas.drawCircle(dotCenter, isMajorDot ? 6.5 : 5.5, activeGlowPaint);

        final Paint activeCorePaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;
        canvas.drawCircle(dotCenter, isMajorDot ? 3.8 : 3.2, activeCorePaint);
      } else if (isPastSecond) {
        // Elapsed second in current minute - filled with ring accent color
        final Paint pastDotPaint = Paint()
          ..color = ringColor.withValues(alpha: 0.85)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(dotCenter, isMajorDot ? 2.6 : 2.0, pastDotPaint);
      } else {
        // Future second in current minute - subtle chip dot
        final Paint inactiveDotPaint = Paint()
          ..color = Colors.white.withValues(alpha: isMajorDot ? 0.32 : 0.18)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(dotCenter, isMajorDot ? 2.2 : 1.6, inactiveDotPaint);
      }
    }

    // 4. Glowing Tip Needle
    if (clampedProgress > 0) {
      final endAngle = startAngle + sweepAngle;
      const needleLength = midStrokeWidth + 4.0;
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
        ..strokeWidth = 3.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
      canvas.drawLine(innerNeedlePos, outerNeedlePos, needleGlowPaint);

      final needlePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(innerNeedlePos, outerNeedlePos, needlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant EclipseRingPainter oldDelegate) {
    return oldDelegate.progressValue != progressValue ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.currentSecond != currentSecond;
  }
}

/// Inter-Ring Gap Plasma Sweeper Painter utilizing the gap space between inner & outer rings
class PrecisionOrbitalScanPainter extends CustomPainter {
  final double progressAngle;
  final Color color;

  PrecisionOrbitalScanPainter({
    required this.progressAngle,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) * 0.46;

    if (outerRadius <= 0) return;

    // Inter-Ring Gap Geometry (14px thickness between outer and inner rings)
    const double gapThickness = 14.0;
    final double midGapRadius = outerRadius - (gapThickness / 2);
    final double innerRadius = outerRadius - gapThickness;

    final gapRect = Rect.fromCircle(center: center, radius: midGapRadius);

    const double sweepArc = math.pi / 2.5; // ~72 degrees trailing wave
    final double startArc = progressAngle - sweepArc;

    // 1. High-Tech Smooth Plasma Wave Arc filling the Inter-Ring Gap
    final Paint plasmaWavePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = gapThickness - 2.0
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: startArc,
        endAngle: progressAngle,
        colors: [
          color.withValues(alpha: 0.0),
          color.withValues(alpha: 0.20),
          color.withValues(alpha: 0.60),
          color.withValues(alpha: 0.95),
        ],
        stops: const [0.0, 0.35, 0.75, 1.0],
        transform: GradientRotation(startArc),
      ).createShader(gapRect);

    // Glowing plasma aura
    final Paint plasmaGlowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = gapThickness
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0)
      ..color = color.withValues(alpha: 0.35);

    canvas.drawArc(gapRect, startArc, sweepArc, false, plasmaGlowPaint);
    canvas.drawArc(gapRect, startArc, sweepArc, false, plasmaWavePaint);

    // 3. Leading Edge Laser Wave Front (Sharp glowing cap across the gap)
    final Offset innerFront = Offset(
      center.dx + innerRadius * math.cos(progressAngle),
      center.dy + innerRadius * math.sin(progressAngle),
    );
    final Offset outerFront = Offset(
      center.dx + outerRadius * math.cos(progressAngle),
      center.dy + outerRadius * math.sin(progressAngle),
    );

    final Paint frontLaserGlow = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawLine(innerFront, outerFront, frontLaserGlow);

    final Paint frontLaserCore = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(innerFront, outerFront, frontLaserCore);
  }

  @override
  bool shouldRepaint(covariant PrecisionOrbitalScanPainter oldDelegate) {
    return oldDelegate.progressAngle != progressAngle ||
        oldDelegate.color != color;
  }
}

// Retain alias for backward compatibility
typedef CometOrbitalPainter = PrecisionOrbitalScanPainter;
