import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.neonComet] theme.
///
/// Features a futuristic clock mechanism with star sparkle / light glare transition on minute pointer:
/// 1. Seconds: Dynamic 60-second comet tail with SweepGradient & glowing tip
/// 2. Minutes: Orbital glassmorphism arrow pointer with animated star sparkle / glare effect
/// 3. Clean Space: All inner colored circular lines/arcs removed
class NeonCometPainter extends CustomPainter {
  final double hoursProgress;   // 0.0 to 1.0 (kept for interface compatibility)
  final double minutesProgress; // 0.0 to 1.0 (60-minute cycle)
  final double secondsProgress; // 0.0 to 1.0 (60-second cycle)
  final double pulseValue;      // Continuous 0.0 to 1.0 pulse progress for sparkle
  final Color secondsColor;
  final Color hoursColor;
  final Color minutesColor;

  // Reusable paint objects to prevent memory allocation during animations
  final Paint _trackPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _arcPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _glowHeadPaint = Paint()
    ..style = PaintingStyle.fill
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);

  final Paint _coreHeadPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = Colors.white;

  final Paint _glassArrowFill = Paint()
    ..style = PaintingStyle.fill
    ..color = Colors.white.withOpacity(0.40);

  final Paint _glassArrowStroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2
    ..color = Colors.white.withOpacity(0.75);

  NeonCometPainter({
    required this.hoursProgress,
    required this.minutesProgress,
    required this.secondsProgress,
    this.pulseValue = 0.0,
    this.secondsColor = const Color(0xFF00E5FF), // Neon Cyan
    this.hoursColor = const Color(0xFF9D4EDD),   // Neon Purple / Magenta
    this.minutesColor = const Color(0xFFFFFFFF), // Glass Pure White
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2 - 10.0;
    if (maxRadius <= 0) return;

    final strokeWidth = math.max(5.0, maxRadius * 0.075);
    final secondRadius = maxRadius;

    // 1. Saniye Göstergesi (Kuyruklu Yıldız - 60s Comet Ring)
    _drawCometRing(
      canvas: canvas,
      center: center,
      radius: secondRadius,
      strokeWidth: strokeWidth,
      progress: secondsProgress,
      baseColor: secondsColor,
    );

    // 2. Dakika Göstergesi (Cam Ok + Yıldız Parlama / Işık Geçiş Efekti)
    final arrowRadius = secondRadius - strokeWidth * 1.5;
    _drawMinuteGlassPointer(
      canvas: canvas,
      center: center,
      radius: arrowRadius,
      progress: minutesProgress,
      pulseVal: pulseValue,
    );
  }

  /// Dynamic 60-second comet tail ring
  void _drawCometRing({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double strokeWidth,
    required double progress,
    required Color baseColor,
  }) {
    final clampedProgress = progress.clamp(0.001, 1.0);

    // Background track (subtle glass white)
    _trackPaint
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = strokeWidth * 0.85;
    canvas.drawCircle(center, radius, _trackPaint);

    final sweepAngle = clampedProgress * 2 * math.pi;
    const startAngle = -math.pi / 2; // 12 o'clock position
    final endAngle = startAngle + sweepAngle;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Fading comet tail with SweepGradient
    _arcPaint.strokeWidth = strokeWidth;
    _arcPaint.shader = SweepGradient(
      endAngle: sweepAngle,
      colors: <Color>[
        baseColor.withOpacity(0.0),
        baseColor.withOpacity(0.20),
        baseColor.withOpacity(0.70),
        baseColor,
      ],
      stops: const <double>[0.0, 0.35, 0.75, 1.0],
      transform: const GradientRotation(startAngle),
    ).createShader(rect);

    canvas.drawArc(rect, startAngle, sweepAngle, false, _arcPaint);

    // Glowing comet head tip
    final headX = center.dx + radius * math.cos(endAngle);
    final headY = center.dy + radius * math.sin(endAngle);
    final headOffset = Offset(headX, headY);
    final headRadius = strokeWidth * 0.90;

    _glowHeadPaint.color = baseColor.withOpacity(0.90);
    canvas.drawCircle(headOffset, headRadius * 1.6, _glowHeadPaint);
    canvas.drawCircle(headOffset, headRadius * 0.65, _coreHeadPaint);
  }

  /// Minute Orbital Glass Arrow Pointer with Star Sparkle / Glare Effect
  void _drawMinuteGlassPointer({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double progress,
    required double pulseVal,
  }) {
    final minuteAngle = (progress * 2 * math.pi) - (math.pi / 2);

    const double arrowLength = 14.0;
    const double arrowWidth = 10.0;

    // Tip points outwards towards the clock rim
    final tip = Offset(
      center.dx + radius * math.cos(minuteAngle),
      center.dy + radius * math.sin(minuteAngle),
    );

    final innerRadius = radius - arrowLength;
    final perpAngle = minuteAngle + (math.pi / 2);

    final leftBase = Offset(
      center.dx + innerRadius * math.cos(minuteAngle) + (arrowWidth / 2) * math.cos(perpAngle),
      center.dy + innerRadius * math.sin(minuteAngle) + (arrowWidth / 2) * math.sin(perpAngle),
    );

    final rightBase = Offset(
      center.dx + innerRadius * math.cos(minuteAngle) - (arrowWidth / 2) * math.cos(perpAngle),
      center.dy + innerRadius * math.sin(minuteAngle) - (arrowWidth / 2) * math.sin(perpAngle),
    );

    final notchOffset = Offset(
      center.dx + (innerRadius + arrowLength * 0.25) * math.cos(minuteAngle),
      center.dy + (innerRadius + arrowLength * 0.25) * math.sin(minuteAngle),
    );

    final Path path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(leftBase.dx, leftBase.dy)
      ..lineTo(notchOffset.dx, notchOffset.dy)
      ..lineTo(rightBase.dx, rightBase.dy)
      ..close();

    // Subtle drop shadow for glassmorphism depth
    canvas.drawShadow(path, Colors.black.withOpacity(0.50), 3.0, true);

    // Glass translucent white fill & crisp border stroke
    canvas.drawPath(path, _glassArrowFill);
    canvas.drawPath(path, _glassArrowStroke);

    // Yıldız Parıldama / Işık Geçiş Efekti (Star Sparkle Glare on tip)
    _drawStarSparkle(canvas: canvas, tip: tip, pulseVal: pulseVal);
  }

  /// Renders a shimmering 4-pointed star flare / light glare effect on the minute pointer tip
  void _drawStarSparkle({
    required Canvas canvas,
    required Offset tip,
    required double pulseVal,
  }) {
    final double sparkleOpacity = 0.65 + 0.35 * math.sin(pulseVal * 4 * math.pi);
    final double flareSize = 5.5 + 2.5 * math.cos(pulseVal * 2 * math.pi);

    final Paint flarePaint = Paint()
      ..color = Colors.white.withOpacity(sparkleOpacity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);

    final Path starPath = Path()
      ..moveTo(tip.dx, tip.dy - flareSize)
      ..quadraticBezierTo(tip.dx, tip.dy, tip.dx + flareSize, tip.dy)
      ..quadraticBezierTo(tip.dx, tip.dy, tip.dx, tip.dy + flareSize)
      ..quadraticBezierTo(tip.dx, tip.dy, tip.dx - flareSize, tip.dy)
      ..quadraticBezierTo(tip.dx, tip.dy, tip.dx, tip.dy - flareSize);

    canvas.drawPath(starPath, flarePaint);

    // Core bright cyan glint
    canvas.drawCircle(
      tip,
      1.3,
      Paint()..color = const Color(0xFF00E5FF).withOpacity(sparkleOpacity),
    );
  }

  @override
  bool shouldRepaint(covariant NeonCometPainter oldDelegate) {
    return oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.minutesProgress != minutesProgress ||
        oldDelegate.pulseValue != pulseValue ||
        oldDelegate.secondsColor != secondsColor;
  }
}
