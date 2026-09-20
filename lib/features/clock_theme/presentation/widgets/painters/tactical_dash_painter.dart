import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.tacticalDash] theme.
///
/// Features a high-contrast HUD/tactical circular indicator with 60 prominent
/// second segments, a dedicated glowing minutes ring, and hour progress arc.
class TacticalDashPainter extends CustomPainter {
  final double secondsProgress; // 0.0 to 1.0 (corresponds to 0..60 seconds)
  final double minutesProgress; // 0.0 to 1.0
  final double hoursProgress;   // 0.0 to 1.0
  final Color activeColor;
  final Color minuteColor;
  final Color hourColor;

  final Paint _activeDashPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _inactiveDashPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _glowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _minuteArcPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _hourArcPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _dotPaint = Paint()
    ..style = PaintingStyle.fill;

  TacticalDashPainter({
    required this.secondsProgress,
    required this.minutesProgress,
    required this.hoursProgress,
    this.activeColor = const Color(0xFF00FF66), // Tactical Cyber Green
    this.minuteColor = const Color(0xFF00E5FF), // High-visibility Cyan
    this.hourColor = const Color(0xFFFF2A6D),   // High-visibility Magenta
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) / 2 - 8.0;
    if (outerRadius <= 0) return;

    final activeSegmentCount = (secondsProgress.clamp(0.0, 1.0) * 60).floor();
    final dashLength = outerRadius * 0.14;

    _activeDashPaint
      ..color = activeColor
      ..strokeWidth = 3.6;

    _inactiveDashPaint
      ..color = activeColor.withOpacity(0.12)
      ..strokeWidth = 2.0;

    _glowPaint
      ..color = activeColor.withOpacity(0.9)
      ..strokeWidth = 6.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);

    // 1. Draw 60 Radial Dashed Seconds Segments
    for (int i = 0; i < 60; i++) {
      final angle = (i * 6.0) * (math.pi / 180.0) - (math.pi / 2);
      final isMajor = i % 5 == 0;
      final currentDashLen = isMajor ? dashLength * 1.4 : dashLength;

      final innerPoint = Offset(
        center.dx + (outerRadius - currentDashLen) * math.cos(angle),
        center.dy + (outerRadius - currentDashLen) * math.sin(angle),
      );
      final outerPoint = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );

      final isActive = i <= activeSegmentCount;
      final isCurrentHead = i == activeSegmentCount;

      if (isActive) {
        if (isCurrentHead) {
          // Extra intense glow & bright tip for active second head
          canvas.drawLine(innerPoint, outerPoint, _glowPaint);
          canvas.drawLine(
            innerPoint,
            outerPoint,
            Paint()
              ..color = Colors.white
              ..strokeWidth = 4.2
              ..strokeCap = StrokeCap.round,
          );

          // Leading tip glowing bullet dot
          canvas.drawCircle(
            outerPoint,
            3.5,
            Paint()
              ..color = Colors.white
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0),
          );
        } else {
          canvas.drawLine(
            innerPoint,
            outerPoint,
            isMajor
                ? (Paint()
                  ..color = activeColor
                  ..strokeWidth = 4.0
                  ..strokeCap = StrokeCap.round)
                : _activeDashPaint,
          );
        }
      } else {
        canvas.drawLine(innerPoint, outerPoint, _inactiveDashPaint);
      }
    }

    // 2. Dedicated Minutes Ring Indicator (Very prominent & easy to read)
    final minutesRadius = outerRadius - dashLength - 12.0;
    if (minutesRadius > 12.0) {
      final minutesRect = Rect.fromCircle(center: center, radius: minutesRadius);

      // Background subtle track for minutes
      canvas.drawCircle(
        center,
        minutesRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..color = minuteColor.withOpacity(0.12),
      );

      // Active Minutes Progress Arc
      final minuteAngle = minutesProgress.clamp(0.001, 1.0) * 2 * math.pi;
      _minuteArcPaint
        ..strokeWidth = 4.5
        ..shader = SweepGradient(
          center: Alignment.center,
          startAngle: 0.0,
          endAngle: minuteAngle,
          colors: <Color>[
            minuteColor.withOpacity(0.2),
            minuteColor,
            Colors.white,
          ],
          stops: const <double>[0.0, 0.8, 1.0],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(minutesRect);

      canvas.drawArc(minutesRect, -math.pi / 2, minuteAngle, false, _minuteArcPaint);

      // Glowing Minute Pointer Head
      final minuteEndAngle = minuteAngle - (math.pi / 2);
      final minuteHead = Offset(
        center.dx + minutesRadius * math.cos(minuteEndAngle),
        center.dy + minutesRadius * math.sin(minuteEndAngle),
      );

      _dotPaint.color = minuteColor.withOpacity(0.9);
      canvas.drawCircle(
        minuteHead,
        6.0,
        Paint()
          ..color = minuteColor.withOpacity(0.8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
      );
      _dotPaint.color = Colors.white;
      canvas.drawCircle(minuteHead, 3.0, _dotPaint);

      // 3. Inner Hours Arc Indicator
      final hoursRadius = minutesRadius - 12.0;
      if (hoursRadius > 10.0) {
        final hoursRect = Rect.fromCircle(center: center, radius: hoursRadius);

        // Background track for hours
        canvas.drawCircle(
          center,
          hoursRadius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = hourColor.withOpacity(0.12),
        );

        final hourAngle = hoursProgress.clamp(0.001, 1.0) * 2 * math.pi;
        _hourArcPaint
          ..strokeWidth = 3.5
          ..shader = SweepGradient(
            center: Alignment.center,
            startAngle: 0.0,
            endAngle: hourAngle,
            colors: <Color>[
              hourColor.withOpacity(0.2),
              hourColor,
            ],
            stops: const <double>[0.0, 1.0],
            transform: const GradientRotation(-math.pi / 2),
          ).createShader(hoursRect);

        canvas.drawArc(hoursRect, -math.pi / 2, hourAngle, false, _hourArcPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant TacticalDashPainter oldDelegate) {
    return oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.minutesProgress != minutesProgress ||
        oldDelegate.hoursProgress != hoursProgress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.minuteColor != minuteColor ||
        oldDelegate.hourColor != hourColor;
  }
}
