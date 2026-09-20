import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.breathingPulse] theme.
///
/// Features a single dynamic outer ring (Seconds) that pulses (scales/glows) rhythmically every second.
class BreathingPulsePainter extends CustomPainter {
  final double pulseValue;      // Continuous 0.0 to 1.0 sine/pulse progress
  final double secondsProgress; // 0.0 to 1.0
  final double minutesProgress; // 0.0 to 1.0 (kept for interface compatibility)
  final double hoursProgress;   // 0.0 to 1.0 (kept for interface compatibility)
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

    // Single Outer Pulsing Seconds Ring
    _drawPulsingOuterRing(
      canvas: canvas,
      center: center,
      radius: outerPulseRadius,
      strokeWidth: ringWidth,
      progress: secondsProgress,
      glowOpacity: glowOpacity,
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

    // Subtle background track (faint glass white)
    _trackPaint
      ..color = Colors.white.withOpacity(0.08)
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

  @override
  bool shouldRepaint(covariant BreathingPulsePainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue ||
        oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.liquidColors != liquidColors;
  }
}
