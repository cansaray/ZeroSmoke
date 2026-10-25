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

/// Dynamic Eclipse Ring Painter for the central timer dial
class EclipseRingPainter extends CustomPainter {
  final Color ringColor;
  final Color backgroundColor;
  final double progressValue;

  EclipseRingPainter({
    required this.ringColor,
    required this.backgroundColor,
    required this.progressValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.44;

    if (radius <= 0) return;

    final bgPaint = Paint()
      ..color = backgroundColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, radius, trackPaint);

    final progressPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progressValue.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant EclipseRingPainter oldDelegate) {
    return oldDelegate.progressValue != progressValue ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.backgroundColor != backgroundColor;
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
