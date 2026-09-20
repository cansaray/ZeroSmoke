import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.tacticalDash] theme.
///
/// Features a high-contrast HUD/tactical circular indicator with 60 prominent
/// second segments that light up sequentially.
class TacticalDashPainter extends CustomPainter {
  final double secondsProgress; // 0.0 to 1.0 (corresponds to 0..60 seconds)
  final double minutesProgress; // 0.0 to 1.0 (kept for interface compatibility)
  final double hoursProgress;   // 0.0 to 1.0 (kept for interface compatibility)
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
      ..color = Colors.white.withOpacity(0.08)
      ..strokeWidth = 2.0;

    _glowPaint
      ..color = activeColor.withOpacity(0.9)
      ..strokeWidth = 6.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);

    // Draw 60 Radial Dashed Seconds Segments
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
  }

  @override
  bool shouldRepaint(covariant TacticalDashPainter oldDelegate) {
    return oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.activeColor != activeColor;
  }
}
