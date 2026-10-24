import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Eclipse Ring Painter for tactical HUD / circular countdown graphics
class EclipseRingPainter extends CustomPainter {
  final Color ringColor;
  final Color backgroundColor;
  final double progressValue;

  const EclipseRingPainter({
    required this.ringColor,
    required this.backgroundColor,
    required this.progressValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.46;

    if (radius <= 0) return;

    // 1. Inner Eclipse Border Line
    final innerEdgePaint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, innerEdgePaint);

    // 2. Progress Arc
    if (progressValue > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final startAngle = -math.pi / 2;
      final sweepAngle = 2 * math.pi * progressValue.clamp(0.0, 1.0);

      final progressPaint = Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4.0);

      canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);

      final sharpProgressPaint = Paint()
        ..color = Colors.white.withOpacity(0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, sweepAngle, false, sharpProgressPaint);
    }
  }

  @override
  bool shouldRepaint(covariant EclipseRingPainter oldDelegate) {
    return oldDelegate.ringColor != ringColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.progressValue != progressValue;
  }
}

/// Comet Orbital Painter for spinning particle effects on dashboard counters
class CometOrbitalPainter extends CustomPainter {
  final double progressAngle;
  final Color color;

  CometOrbitalPainter({
    required this.progressAngle,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.46;

    if (radius <= 0) return;

    final double headX = center.dx + radius * math.cos(progressAngle);
    final double headY = center.dy + radius * math.sin(progressAngle);
    final headCenter = Offset(headX, headY);

    final double trailSweepAngle = math.pi / 4;
    final double trailStartAngle = progressAngle - trailSweepAngle;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final Paint trailPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: trailStartAngle,
        endAngle: progressAngle,
        colors: [
          color.withOpacity(0.0),
          color.withOpacity(0.35),
          color.withOpacity(0.85),
          Colors.white,
        ],
        stops: const [0.0, 0.4, 0.85, 1.0],
        transform: GradientRotation(trailStartAngle),
      ).createShader(rect);

    canvas.drawArc(rect, trailStartAngle, trailSweepAngle, false, trailPaint);

    final Paint deepGlowPaint = Paint()
      ..color = color.withOpacity(0.60)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(headCenter, 11.0, deepGlowPaint);

    final Paint sharpGlowPaint = Paint()
      ..color = const Color(0xFF00E5FF).withOpacity(0.85)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(headCenter, 6.5, sharpGlowPaint);

    final Paint corePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(headCenter, 3.5, corePaint);

    final flarePath = Path();
    const double flareSize = 7.0;
    flarePath.moveTo(headCenter.dx, headCenter.dy - flareSize);
    flarePath.quadraticBezierTo(headCenter.dx, headCenter.dy, headCenter.dx + flareSize, headCenter.dy);
    flarePath.quadraticBezierTo(headCenter.dx, headCenter.dy, headCenter.dx, headCenter.dy + flareSize);
    flarePath.quadraticBezierTo(headCenter.dx, headCenter.dy, headCenter.dx - flareSize, headCenter.dy);
    flarePath.quadraticBezierTo(headCenter.dx, headCenter.dy, headCenter.dx, headCenter.dy - flareSize);
    flarePath.close();

    final Paint flarePaint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.fill;
    canvas.drawPath(flarePath, flarePaint);
  }

  @override
  bool shouldRepaint(covariant CometOrbitalPainter oldDelegate) {
    return oldDelegate.progressAngle != progressAngle || oldDelegate.color != color;
  }
}
