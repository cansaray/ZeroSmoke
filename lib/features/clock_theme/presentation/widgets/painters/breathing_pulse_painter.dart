import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.breathingPulse] theme.
///
/// Features a dynamic outer ring that pulses (scales/glows) rhythmically every second,
/// while inner rings use smooth, liquid-like gradient transitions.
class BreathingPulsePainter extends CustomPainter {
  final double pulseValue;      // Continuous 0.0 to 1.0 sine/pulse progress
  final double secondsProgress; // 0.0 to 1.0
  final double minutesProgress; // 0.0 to 1.0
  final double hoursProgress;   // 0.0 to 1.0
  final List<Color> liquidColors;

  final Paint _outerGlowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0);

  final Paint _outerRingPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _innerLiquidPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _trackPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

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
    final baseMaxRadius = math.min(size.width, size.height) / 2 - 16.0;
    if (baseMaxRadius <= 0) return;

    // Breathing pulse scale factor (sine curve expansion)
    final pulseFactor = math.sin(pulseValue * 2 * math.pi);
    final outerPulseRadius = baseMaxRadius + (pulseFactor * 4.5);
    final glowOpacity = (0.35 + (pulseFactor + 1) * 0.3).clamp(0.2, 0.95);

    final ringWidth = math.max(6.0, baseMaxRadius * 0.085);
    final gap = ringWidth * 1.4;

    // 1. Draw Outer Pulsing Seconds Ring
    _drawPulsingOuterRing(
      canvas: canvas,
      center: center,
      radius: outerPulseRadius,
      strokeWidth: ringWidth,
      progress: secondsProgress,
      glowOpacity: glowOpacity,
    );

    // 2. Draw Middle Liquid Minutes Ring
    _drawLiquidRing(
      canvas: canvas,
      center: center,
      radius: baseMaxRadius - gap,
      strokeWidth: ringWidth,
      progress: minutesProgress,
      rotationOffset: pulseValue * math.pi,
      colors: <Color>[
        liquidColors[1],
        liquidColors[3],
        liquidColors[0],
      ],
    );

    // 3. Draw Inner Liquid Hours Ring
    _drawLiquidRing(
      canvas: canvas,
      center: center,
      radius: baseMaxRadius - (gap * 2.0),
      strokeWidth: ringWidth,
      progress: hoursProgress,
      rotationOffset: -pulseValue * math.pi,
      colors: <Color>[
        liquidColors[0],
        liquidColors[2],
        liquidColors[1],
      ],
    );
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

    // Subtle background track
    _trackPaint
      ..color = primaryLiquid.withOpacity(0.1)
      ..strokeWidth = strokeWidth * 0.8;
    canvas.drawCircle(center, radius, _trackPaint);

    // Pulsing Outer Blur Aura
    _outerGlowPaint
      ..strokeWidth = strokeWidth * 2.2
      ..color = secondaryLiquid.withOpacity(glowOpacity * 0.8);
    canvas.drawArc(rect, startAngle, sweepAngle, false, _outerGlowPaint);

    // Outer Main Pulsing Arc
    _outerRingPaint
      ..strokeWidth = strokeWidth
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: 0.0,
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

  void _drawLiquidRing({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double strokeWidth,
    required double progress,
    required double rotationOffset,
    required List<Color> colors,
  }) {
    final clampedProgress = progress.clamp(0.001, 1.0);
    final sweepAngle = clampedProgress * 2 * math.pi;
    const startAngle = -math.pi / 2;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Subtle background track
    _trackPaint
      ..color = colors.first.withOpacity(0.08)
      ..strokeWidth = strokeWidth * 0.8;
    canvas.drawCircle(center, radius, _trackPaint);

    // Smooth Liquid Gradient Transition
    _innerLiquidPaint
      ..strokeWidth = strokeWidth
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: 0.0,
        endAngle: sweepAngle,
        colors: <Color>[
          colors[0].withOpacity(0.3),
          colors[1],
          colors[2],
        ],
        stops: const <double>[0.0, 0.5, 1.0],
        transform: GradientRotation(startAngle + rotationOffset * 0.1),
      ).createShader(rect);

    canvas.drawArc(rect, startAngle, sweepAngle, false, _innerLiquidPaint);
  }

  @override
  bool shouldRepaint(covariant BreathingPulsePainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue ||
        oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.minutesProgress != minutesProgress ||
        oldDelegate.hoursProgress != hoursProgress ||
        oldDelegate.liquidColors != liquidColors;
  }
}
