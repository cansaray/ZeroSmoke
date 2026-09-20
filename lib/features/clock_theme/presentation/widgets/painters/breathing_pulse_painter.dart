import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.breathingPulse] theme.
///
/// Features a futuristic 3-element pulsing clock mechanism:
/// 1. Seconds: Outer dynamic comet ring with pulse scale & glow
/// 2. Hours: 24-hour dynamic progress arc
/// 3. Minutes: Orbital glassmorphism arrow pointer on the inner rim
/// 4. Forbidden Dial: Zero tick marks, zero numbers, 100% clean breathing space
class BreathingPulsePainter extends CustomPainter {
  final double pulseValue;      // Continuous 0.0 to 1.0 sine/pulse progress
  final double secondsProgress; // 0.0 to 1.0 (60-second scale)
  final double minutesProgress; // 0.0 to 1.0 (60-minute scale)
  final double hoursProgress;   // 0.0 to 1.0 (24-hour scale)
  final List<Color> liquidColors;

  final Paint _outerGlowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0);

  final Paint _outerRingPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _trackPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _glassArrowFill = Paint()
    ..style = PaintingStyle.fill
    ..color = Colors.white.withOpacity(0.40);

  final Paint _glassArrowStroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2
    ..color = Colors.white.withOpacity(0.75);

  BreathingPulsePainter({
    required this.pulseValue,
    required this.secondsProgress,
    required this.minutesProgress,
    required this.hoursProgress,
    this.liquidColors = const <Color>[
      Color(0xFF9D4EDD), // Quantum Purple
      Color(0xFF00F5D4), // Soft Aqua
      Color(0xFF7B2CBF), // Deep Violet
      Color(0xFF3A86FF), // Electric Royal Blue
    ],
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseMaxRadius = math.min(size.width, size.height) / 2 - 14.0;
    if (baseMaxRadius <= 0) return;

    // Breathing pulse scale factor
    final pulseFactor = math.sin(pulseValue * 2 * math.pi);
    final outerPulseRadius = baseMaxRadius + (pulseFactor * 4.5);
    final glowOpacity = (0.35 + (pulseFactor + 1) * 0.3).clamp(0.2, 0.95);

    final ringWidth = math.max(5.0, baseMaxRadius * 0.08);
    final hourRadius = outerPulseRadius - ringWidth * 1.5;

    // 1. Saniye: Pulsing Comet Ring (60s)
    _drawPulsingOuterRing(
      canvas: canvas,
      center: center,
      radius: outerPulseRadius,
      strokeWidth: ringWidth,
      progress: secondsProgress,
      glowOpacity: glowOpacity,
    );

    // 2. Saat: 24 Saatlik Dinamik Progress Çerçeve Arc
    _drawHourArc(
      canvas: canvas,
      center: center,
      radius: hourRadius,
      strokeWidth: ringWidth * 0.75,
      progress: hoursProgress,
      baseColor: liquidColors[0],
    );

    // 3. Dakika: Cam Ok / Orbital Glass Pointer
    final arrowRadius = hourRadius - ringWidth * 1.2;
    _drawMinuteGlassPointer(
      canvas: canvas,
      center: center,
      radius: arrowRadius,
      progress: minutesProgress,
    );

    // 4. Kadran Yasak: Sıfır çentik!
  }

  void _drawPulsingOuterRing({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double strokeWidth,
    required double progress,
    required double glowOpacity,
  }) {
    final clampedProgress = progress.clamp(0.001, 1.0);
    final sweepAngle = clampedProgress * 2 * math.pi;
    const startAngle = -math.pi / 2;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final primaryLiquid = liquidColors[0];
    final secondaryLiquid = liquidColors[1];

    _trackPaint
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = strokeWidth * 0.85;
    canvas.drawCircle(center, radius, _trackPaint);

    _outerGlowPaint
      ..strokeWidth = strokeWidth * 2.2
      ..color = secondaryLiquid.withOpacity(glowOpacity * 0.8);
    canvas.drawArc(rect, startAngle, sweepAngle, false, _outerGlowPaint);

    _outerRingPaint
      ..strokeWidth = strokeWidth
      ..shader = SweepGradient(
        endAngle: sweepAngle,
        colors: <Color>[
          primaryLiquid.withOpacity(0.2),
          secondaryLiquid,
          Colors.white,
        ],
        stops: const <double>[0.0, 0.8, 1.0],
        transform: const GradientRotation(startAngle),
      ).createShader(rect);

    canvas.drawArc(rect, startAngle, sweepAngle, false, _outerRingPaint);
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

    _outerRingPaint
      ..strokeWidth = strokeWidth
      ..shader = SweepGradient(
        endAngle: sweepAngle,
        colors: <Color>[
          baseColor.withOpacity(0.2),
          baseColor.withOpacity(0.8),
          baseColor,
        ],
        stops: const <double>[0.0, 0.6, 1.0],
        transform: const GradientRotation(startAngle),
      ).createShader(rect);

    canvas.drawArc(rect, startAngle, sweepAngle, false, _outerRingPaint);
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

  @override
  bool shouldRepaint(covariant BreathingPulsePainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue ||
        oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.minutesProgress != minutesProgress ||
        oldDelegate.hoursProgress != hoursProgress;
  }
}
