import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.neonComet] theme.
///
/// Features 3 concentric rings (Hours, Minutes, Seconds) with sweeping comet tails
/// rendered using [SweepGradient] and intensely glowing heads with [MaskFilter.blur].
class NeonCometPainter extends CustomPainter {
  final double hoursProgress;   // 0.0 to 1.0
  final double minutesProgress; // 0.0 to 1.0
  final double secondsProgress; // 0.0 to 1.0
  final Color hoursColor;
  final Color minutesColor;
  final Color secondsColor;

  // Reusable paint objects to avoid garbage collection pressure during animations
  final Paint _trackPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _arcPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _glowHeadPaint = Paint()
    ..style = PaintingStyle.fill
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.0);

  final Paint _coreHeadPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = Colors.white;

  NeonCometPainter({
    required this.hoursProgress,
    required this.minutesProgress,
    required this.secondsProgress,
    this.hoursColor = const Color(0xFFFF007F), // Neon Magenta
    this.minutesColor = const Color(0xFF7000FF), // Neon Purple
    this.secondsColor = const Color(0xFF00E5FF), // Neon Cyan
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2 - 12.0;
    if (maxRadius <= 0) return;

    final ringWidth = math.max(6.0, maxRadius * 0.08);
    final ringGap = ringWidth * 1.35;

    // Outer Ring: Seconds
    _drawCometRing(
      canvas: canvas,
      center: center,
      radius: maxRadius,
      strokeWidth: ringWidth,
      progress: secondsProgress,
      baseColor: secondsColor,
    );

    // Middle Ring: Minutes
    _drawCometRing(
      canvas: canvas,
      center: center,
      radius: maxRadius - ringGap,
      strokeWidth: ringWidth,
      progress: minutesProgress,
      baseColor: minutesColor,
    );

    // Inner Ring: Hours
    _drawCometRing(
      canvas: canvas,
      center: center,
      radius: maxRadius - (ringGap * 2),
      strokeWidth: ringWidth,
      progress: hoursProgress,
      baseColor: hoursColor,
    );
  }

  void _drawCometRing({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double strokeWidth,
    required double progress,
    required Color baseColor,
  }) {
    final clampedProgress = progress.clamp(0.001, 1.0);

    // 1. Draw subtle background track
    _trackPaint
      ..color = baseColor.withOpacity(0.08)
      ..strokeWidth = strokeWidth * 0.85;
    canvas.drawCircle(center, radius, _trackPaint);

    final sweepAngle = clampedProgress * 2 * math.pi;
    const startAngle = -math.pi / 2; // 12 o'clock position
    final endAngle = startAngle + sweepAngle;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // 2. Draw comet tail using a SweepGradient rotated to start at 12 o'clock
    _arcPaint.strokeWidth = strokeWidth;
    _arcPaint.shader = SweepGradient(
      center: Alignment.center,
      startAngle: 0.0,
      endAngle: sweepAngle,
      colors: <Color>[
        baseColor.withOpacity(0.0),
        baseColor.withOpacity(0.15),
        baseColor.withOpacity(0.65),
        baseColor,
      ],
      stops: const <double>[0.0, 0.35, 0.75, 1.0],
      transform: GradientRotation(startAngle),
    ).createShader(rect);

    canvas.drawArc(rect, startAngle, sweepAngle, false, _arcPaint);

    // 3. Draw glowing comet head at the leading tip
    final headX = center.dx + radius * math.cos(endAngle);
    final headY = center.dy + radius * math.sin(endAngle);
    final headOffset = Offset(headX, headY);
    final headRadius = strokeWidth * 0.95;

    // Glowing blur aura
    _glowHeadPaint.color = baseColor.withOpacity(0.95);
    canvas.drawCircle(headOffset, headRadius * 1.6, _glowHeadPaint);

    // Bright solid core
    canvas.drawCircle(headOffset, headRadius * 0.65, _coreHeadPaint);
  }

  @override
  bool shouldRepaint(covariant NeonCometPainter oldDelegate) {
    return oldDelegate.hoursProgress != hoursProgress ||
        oldDelegate.minutesProgress != minutesProgress ||
        oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.hoursColor != hoursColor ||
        oldDelegate.minutesColor != minutesColor ||
        oldDelegate.secondsColor != secondsColor;
  }
}
