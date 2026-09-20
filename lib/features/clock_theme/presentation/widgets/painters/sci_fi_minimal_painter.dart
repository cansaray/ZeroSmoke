import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.sciFiMinimal] theme.
///
/// Strips away dark background tracks while featuring prominent, high-intensity
/// laser pointer dots orbiting with elegant fading arc trails and subtle cardinal HUD notches.
class SciFiMinimalPainter extends CustomPainter {
  final double hoursProgress;   // 0.0 to 1.0
  final double minutesProgress; // 0.0 to 1.0
  final double secondsProgress; // 0.0 to 1.0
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

  final Paint _notchPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  SciFiMinimalPainter({
    required this.hoursProgress,
    required this.minutesProgress,
    required this.secondsProgress,
    this.hoursColor = const Color(0xFFFF2A6D),   // Laser Magenta
    this.minutesColor = const Color(0xFF00E5FF), // High-visibility Laser Cyan
    this.secondsColor = const Color(0xFFFFD200), // Laser Vivid Gold/Yellow
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2 - 12.0;
    if (maxRadius <= 0) return;

    final radiusStep = maxRadius * 0.28;

    // 1. Draw subtle Sci-Fi Cardinal Notches for clear reading
    _drawCardinalNotches(canvas, center, maxRadius);
    _drawCardinalNotches(canvas, center, maxRadius - radiusStep);

    // 2. Outer Orbit: Prominent Seconds Laser
    _drawOrbitingLaser(
      canvas: canvas,
      center: center,
      radius: maxRadius,
      progress: secondsProgress,
      laserColor: secondsColor,
      dotRadius: 6.0,             // Prominent second dot
      trailSweep: math.pi / 2.0,  // ~90 degree long laser trail
    );

    // 3. Middle Orbit: Dedicated Minutes Laser
    _drawOrbitingLaser(
      canvas: canvas,
      center: center,
      radius: maxRadius - radiusStep,
      progress: minutesProgress,
      laserColor: minutesColor,
      dotRadius: 6.5,             // Prominent minute dot
      trailSweep: math.pi / 2.5,  // ~72 degree trail
    );

    // 4. Inner Orbit: Hours Laser
    _drawOrbitingLaser(
      canvas: canvas,
      center: center,
      radius: maxRadius - (radiusStep * 2.0),
      progress: hoursProgress,
      laserColor: hoursColor,
      dotRadius: 7.0,
      trailSweep: math.pi / 3.0,  // ~60 degree trail
    );
  }

  void _drawCardinalNotches(Canvas canvas, Offset center, double radius) {
    _notchPaint
      ..color = Colors.white.withOpacity(0.15)
      ..strokeWidth = 1.5;

    for (int i = 0; i < 4; i++) {
      final angle = (i * math.pi / 2) - (math.pi / 2);
      final p1 = Offset(
        center.dx + (radius - 3) * math.cos(angle),
        center.dy + (radius - 3) * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + (radius + 3) * math.cos(angle),
        center.dy + (radius + 3) * math.sin(angle),
      );
      canvas.drawLine(p1, p2, _notchPaint);
    }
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

    // 1. Fading Laser Trail Arc
    _trailPaint.strokeWidth = dotRadius * 1.5;
    _trailPaint.shader = SweepGradient(
      center: Alignment.center,
      startAngle: 0.0,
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

    // 2. Orbiting Laser Pointer Head
    final dotX = center.dx + radius * math.cos(currentAngle);
    final dotY = center.dy + radius * math.sin(currentAngle);
    final dotOffset = Offset(dotX, dotY);

    // Outer Intense Blur Aura
    _glowDotPaint.color = laserColor.withOpacity(0.95);
    canvas.drawCircle(dotOffset, dotRadius * 2.8, _glowDotPaint);

    // Mid Laser Tint
    _midDotPaint.color = laserColor;
    canvas.drawCircle(dotOffset, dotRadius * 1.35, _midDotPaint);

    // High Intensity White Core
    canvas.drawCircle(dotOffset, dotRadius * 0.6, _coreDotPaint);
  }

  @override
  bool shouldRepaint(covariant SciFiMinimalPainter oldDelegate) {
    return oldDelegate.hoursProgress != hoursProgress ||
        oldDelegate.minutesProgress != minutesProgress ||
        oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.hoursColor != hoursColor ||
        oldDelegate.minutesColor != minutesColor ||
        oldDelegate.secondsColor != secondsColor;
  }
}
