import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.sciFiMinimal] theme.
///
/// Features a clean laser clock mechanism with star sparkle / light glare transition on minute pointer:
/// 1. Seconds: Orbiting laser pointer head with fading laser trail
/// 2. Minutes: Orbital glassmorphism arrow pointer with animated star sparkle / glare effect
/// 3. Clean Space: All inner colored circular lines/arcs removed
class SciFiMinimalPainter extends CustomPainter {
  final double hoursProgress;   // 0.0 to 1.0 (kept for interface compatibility)
  final double minutesProgress; // 0.0 to 1.0 (60-minute scale)
  final double secondsProgress; // 0.0 to 1.0 (60-second scale)
  final double pulseValue;      // Continuous 0.0 to 1.0 pulse progress for sparkle
  final Color hoursColor;
  final Color minutesColor;
  final Color secondsColor;

  final Paint _trailPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _glowDotPaint = Paint()
    ..style = PaintingStyle.fill
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0);

  final Paint _midDotPaint = Paint()..style = PaintingStyle.fill;

  final Paint _coreDotPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = Colors.white;

  final Paint _glassArrowFill = Paint()
    ..style = PaintingStyle.fill
    ..color = Colors.white.withOpacity(0.40);

  final Paint _glassArrowStroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2
    ..color = Colors.white.withOpacity(0.75);

  SciFiMinimalPainter({
    required this.hoursProgress,
    required this.minutesProgress,
    required this.secondsProgress,
    this.pulseValue = 0.0,
    this.hoursColor = const Color(0xFFFF2A6D),   // Laser Magenta
    this.minutesColor = const Color(0xFFFFFFFF), // Glass Pure White
    this.secondsColor = const Color(0xFFFFD200), // Laser Vivid Gold/Yellow
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2 - 10.0;
    if (maxRadius <= 0) return;

    final strokeWidth = math.max(5.0, maxRadius * 0.075);
    final secondRadius = maxRadius;

    // 1. Saniye Göstergesi (Orbiting Laser Pointer - Outer 60s)
    _drawOrbitingLaser(
      canvas: canvas,
      center: center,
      radius: secondRadius,
      progress: secondsProgress,
      laserColor: secondsColor,
      dotRadius: 5.5,
      trailSweep: math.pi / 2.0,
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

    canvas.drawShadow(path, Colors.black.withOpacity(0.50), 3.0, true);
    canvas.drawPath(path, _glassArrowFill);
    canvas.drawPath(path, _glassArrowStroke);

    // Yıldız Parıldama / Işık Geçiş Efekti
    _drawStarSparkle(canvas: canvas, tip: tip, pulseVal: pulseVal);
  }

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

    canvas.drawCircle(
      tip,
      1.3,
      Paint()..color = const Color(0xFF00E5FF).withOpacity(sparkleOpacity),
    );
  }

  void _drawOrbitingLaser({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double progress,
    required Color laserColor,
    required double dotRadius,
    required double trailSweep,
  }) {
    final currentAngle = (progress * 2 * math.pi) - (math.pi / 2);
    final trailStartAngle = currentAngle - trailSweep;

    final rect = Rect.fromCircle(center: center, radius: radius);

    _trailPaint.strokeWidth = dotRadius * 1.5;
    _trailPaint.shader = SweepGradient(
      endAngle: trailSweep,
      colors: <Color>[
        laserColor.withOpacity(0.0),
        laserColor.withOpacity(0.3),
        laserColor.withOpacity(0.95),
      ],
      stops: const <double>[0.0, 0.35, 1.0],
      transform: GradientRotation(trailStartAngle),
    ).createShader(rect);

    canvas.drawArc(rect, trailStartAngle, trailSweep, false, _trailPaint);

    final dotX = center.dx + radius * math.cos(currentAngle);
    final dotY = center.dy + radius * math.sin(currentAngle);
    final dotOffset = Offset(dotX, dotY);

    _glowDotPaint.color = laserColor.withOpacity(0.95);
    canvas.drawCircle(dotOffset, dotRadius * 2.8, _glowDotPaint);

    _midDotPaint.color = laserColor;
    canvas.drawCircle(dotOffset, dotRadius * 1.35, _midDotPaint);

    canvas.drawCircle(dotOffset, dotRadius * 0.6, _coreDotPaint);
  }

  @override
  bool shouldRepaint(covariant SciFiMinimalPainter oldDelegate) {
    return oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.minutesProgress != minutesProgress ||
        oldDelegate.pulseValue != pulseValue ||
        oldDelegate.secondsColor != secondsColor;
  }
}
