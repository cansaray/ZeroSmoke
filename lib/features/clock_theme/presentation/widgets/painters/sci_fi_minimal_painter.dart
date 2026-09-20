import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.sciFiMinimal] theme.
///
/// Features a futuristic 3-element laser clock mechanism:
/// 1. Seconds: Orbiting laser pointer head with fading laser trail
/// 2. Hours: 24-hour dynamic laser progress arc
/// 3. Minutes: Orbital glassmorphism arrow pointer on the inner rim
/// 4. Forbidden Dial: Zero notches, zero tick marks, 100% clean breathing space
class SciFiMinimalPainter extends CustomPainter {
  final double hoursProgress;   // 0.0 to 1.0 (24-hour scale)
  final double minutesProgress; // 0.0 to 1.0 (60-minute scale)
  final double secondsProgress; // 0.0 to 1.0 (60-second scale)
  final Color hoursColor;
  final Color minutesColor;
  final Color secondsColor;

  final Paint _trailPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _trackPaint = Paint()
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
    final hourRadius = maxRadius - strokeWidth * 1.5;

    // 1. Saniye: Orbiting Laser Pointer (Outer 60s)
    _drawOrbitingLaser(
      canvas: canvas,
      center: center,
      radius: secondRadius,
      progress: secondsProgress,
      laserColor: secondsColor,
      dotRadius: 5.5,
      trailSweep: math.pi / 2.0,
    );

    // 2. Saat: 24 Saatlik Dinamik Progress Çerçeve Arc
    _drawHourArc(
      canvas: canvas,
      center: center,
      radius: hourRadius,
      strokeWidth: strokeWidth * 0.75,
      progress: hoursProgress,
      baseColor: hoursColor,
    );

    // 3. Dakika: Cam Ok / Orbital Glass Pointer
    final arrowRadius = hourRadius - strokeWidth * 1.2;
    _drawMinuteGlassPointer(
      canvas: canvas,
      center: center,
      radius: arrowRadius,
      progress: minutesProgress,
    );

    // 4. Kadran Yasak: Sıfır çentik!
  }

  void _drawHourArc({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double strokeWidth,
    required double progress,
    required Color baseColor,
  }) {
    final clampedProgress = progress.clamp(0.001, 1.0);

    _trackPaint
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, _trackPaint);

    final sweepAngle = clampedProgress * 2 * math.pi;
    const startAngle = -math.pi / 2;

    final rect = Rect.fromCircle(center: center, radius: radius);

    _trailPaint.strokeWidth = strokeWidth;
    _trailPaint.shader = SweepGradient(
      endAngle: sweepAngle,
      colors: <Color>[
        baseColor.withOpacity(0.2),
        baseColor.withOpacity(0.8),
        baseColor,
      ],
      stops: const <double>[0.0, 0.6, 1.0],
      transform: const GradientRotation(startAngle),
    ).createShader(rect);

    canvas.drawArc(rect, startAngle, sweepAngle, false, _trailPaint);
  }

  void _drawMinuteGlassPointer({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double progress,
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
        oldDelegate.hoursProgress != hoursProgress ||
        oldDelegate.secondsColor != secondsColor;
  }
}
