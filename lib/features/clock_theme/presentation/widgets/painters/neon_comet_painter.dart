import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.neonComet] theme.
///
/// Features a futuristic 3-element clock mechanism:
/// 1. Seconds (Outer Comet Ring): Dynamic 60-second comet tail with SweepGradient & glowing tip
/// 2. Hours (Outer Arc): Dynamic 24-hour progress arc tracking current hour of the day
/// 3. Minutes (Orbital Glass Arrow Pointer): Orbital glassmorphism arrow pointing outward from inner rim
/// 4. Forbidden Dial: Zero tick marks, zero numbers, 100% clean breathing space in center
class NeonCometPainter extends CustomPainter {
  final double hoursProgress;   // 0.0 to 1.0 (24-hour cycle)
  final double minutesProgress; // 0.0 to 1.0 (60-minute cycle)
  final double secondsProgress; // 0.0 to 1.0 (60-second cycle)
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
    final hourRadius = maxRadius - strokeWidth * 1.5;

    // 1. Saniye (Kuyruklu Yıldız - 60s Comet Ring)
    _drawCometRing(
      canvas: canvas,
      center: center,
      radius: secondRadius,
      strokeWidth: strokeWidth,
      progress: secondsProgress,
      baseColor: secondsColor,
    );

    // 2. Saat (24 Saatlik Dinamik Progress Çerçeve)
    _drawHourArc(
      canvas: canvas,
      center: center,
      radius: hourRadius,
      strokeWidth: strokeWidth * 0.75,
      progress: hoursProgress,
      baseColor: hoursColor,
    );

    // 3. Dakika (Cam Ok / Orbital Glass Arrow Pointer)
    final arrowRadius = hourRadius - strokeWidth * 1.2;
    _drawMinuteGlassPointer(
      canvas: canvas,
      center: center,
      radius: arrowRadius,
      progress: minutesProgress,
    );

    // 4. Kadran Yasak: Sıfır çentik, sıfır rakam, sıfır kadran çizgisi!
  }

  /// 1. Dynamic 60-second comet tail ring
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

  /// 2. Dynamic 24-hour progress arc
  void _drawHourArc({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double strokeWidth,
    required double progress,
    required Color baseColor,
  }) {
    final clampedProgress = progress.clamp(0.001, 1.0);

    // Background hour track
    _trackPaint
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, _trackPaint);

    final sweepAngle = clampedProgress * 2 * math.pi;
    const startAngle = -math.pi / 2;

    final rect = Rect.fromCircle(center: center, radius: radius);

    _arcPaint.strokeWidth = strokeWidth;
    _arcPaint.shader = SweepGradient(
      endAngle: sweepAngle,
      colors: <Color>[
        baseColor.withOpacity(0.2),
        baseColor.withOpacity(0.8),
        baseColor,
      ],
      stops: const <double>[0.0, 0.6, 1.0],
      transform: const GradientRotation(startAngle),
    ).createShader(rect);

    canvas.drawArc(rect, startAngle, sweepAngle, false, _arcPaint);
  }

  /// 3. Minute Orbital Glass Arrow Pointer
  void _drawMinuteGlassPointer({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double progress,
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
  }

  @override
  bool shouldRepaint(covariant NeonCometPainter oldDelegate) {
    return oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.minutesProgress != minutesProgress ||
        oldDelegate.hoursProgress != hoursProgress ||
        oldDelegate.secondsColor != secondsColor;
  }
}
