import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.tacticalDash] theme.
///
/// Features a clean tactical clock mechanism with star sparkle / light glare transition on minute pointer:
/// 1. Seconds: 60 sequential tactical dash segments with glowing head
/// 2. Minutes: Orbital glassmorphism arrow pointer with animated star sparkle / glare effect
/// 3. AOD Mode HUD Details: Minimalist cardinal numbers (12, 3, 6, 9) and kinetic minute text.
class TacticalDashPainter extends CustomPainter {
  final double secondsProgress; // 0.0 to 1.0 (60-second scale)
  final double minutesProgress; // 0.0 to 1.0 (60-minute scale)
  final double hoursProgress;   // 0.0 to 1.0 (kept for interface compatibility)
  final double pulseValue;      // Continuous 0.0 to 1.0 pulse progress for sparkle
  final Color activeColor;
  final Color minuteColor;
  final Color hourColor;
  final bool isAODMode;

  final Paint _activeDashPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _inactiveDashPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _glowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _glassArrowFill = Paint()
    ..style = PaintingStyle.fill
    ..color = Colors.white.withOpacity(0.40);

  final Paint _glassArrowStroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2
    ..color = Colors.white.withOpacity(0.75);

  TacticalDashPainter({
    required this.secondsProgress,
    required this.minutesProgress,
    required this.hoursProgress,
    this.pulseValue = 0.0,
    this.activeColor = const Color(0xFF00FF66), // Tactical Cyber Green
    this.minuteColor = const Color(0xFFFFFFFF), // Glass Pure White
    this.hourColor = const Color(0xFFFF2A6D),   // High-visibility Magenta
    this.isAODMode = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) / 2 - 8.0;
    if (outerRadius <= 0) return;

    final dashLength = outerRadius * 0.12;

    // 1. Saniye Göstergesi (60 Tactical Dashed Segments)
    _drawTacticalDashes(canvas, center, outerRadius, dashLength);

    // 2. Dakika Göstergesi (Cam Ok + Yıldız Parlama / Işık Geçiş Efekti)
    final arrowRadius = outerRadius - dashLength - 6.0;
    _drawMinuteGlassPointer(
      canvas: canvas,
      center: center,
      radius: arrowRadius,
      progress: minutesProgress,
      pulseVal: pulseValue,
    );

    // 3. AOD Mode HUD Details (Minimalist Cardinal numbers & Kinetic Minute)
    if (isAODMode) {
      _drawCardinalNumbers(canvas, center, outerRadius - dashLength - 16.0);
      _drawKineticMinute(
        canvas: canvas,
        center: center,
        radius: arrowRadius,
        progress: minutesProgress,
      );
    }
  }

  void _drawTacticalDashes(
    Canvas canvas,
    Offset center,
    double outerRadius,
    double dashLength,
  ) {
    final activeSegmentCount = (secondsProgress.clamp(0.0, 1.0) * 60).floor();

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

    for (int i = 0; i < 60; i++) {
      final angle = (i * 6.0) * (math.pi / 180.0) - (math.pi / 2);

      final innerPoint = Offset(
        center.dx + (outerRadius - dashLength) * math.cos(angle),
        center.dy + (outerRadius - dashLength) * math.sin(angle),
      );
      final outerPoint = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );

      final isActive = i <= activeSegmentCount;
      final isCurrentHead = i == activeSegmentCount;

      if (isActive) {
        if (isCurrentHead) {
          canvas.drawLine(innerPoint, outerPoint, _glowPaint);
          canvas.drawLine(
            innerPoint,
            outerPoint,
            Paint()
              ..color = Colors.white
              ..strokeWidth = 4.2
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawCircle(
            outerPoint,
            3.5,
            Paint()
              ..color = Colors.white
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0),
          );
        } else {
          canvas.drawLine(innerPoint, outerPoint, _activeDashPaint);
        }
      } else {
        canvas.drawLine(innerPoint, outerPoint, _inactiveDashPaint);
      }
    }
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
      Paint()..color = const Color(0xFF00FF66).withOpacity(sparkleOpacity),
    );
  }

  void _drawCardinalNumbers(Canvas canvas, Offset center, double radius) {
    final TextPainter textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    const Map<int, double> cardinalAngles = <int, double>{
      12: 0.0,
      3: math.pi / 2,
      6: math.pi,
      9: (3 * math.pi) / 2,
    };

    cardinalAngles.forEach((int number, double angle) {
      final double x = center.dx + radius * math.sin(angle);
      final double y = center.dy - radius * math.cos(angle);

      textPainter.text = TextSpan(
        text: number.toString(),
        style: TextStyle(
          color: Colors.white.withOpacity(0.25),
          fontSize: 11,
          fontWeight: FontWeight.w300, // Very thin/light font
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    });
  }

  void _drawKineticMinute({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double progress,
  }) {
    final int currentMinute = ((progress * 60).round()) % 60;
    final double minuteAngle = (progress * 2 * math.pi) - (math.pi / 2);

    final double textRadius = radius + 16.0;
    final double x = center.dx + textRadius * math.cos(minuteAngle);
    final double y = center.dy + textRadius * math.sin(minuteAngle);

    final TextPainter textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    textPainter.text = TextSpan(
      text: currentMinute.toString().padLeft(2, '0'),
      style: TextStyle(
        color: activeColor,
        fontSize: 10,
        fontWeight: FontWeight.bold,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(x - textPainter.width / 2, y - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant TacticalDashPainter oldDelegate) {
    return oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.minutesProgress != minutesProgress ||
        oldDelegate.pulseValue != pulseValue ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.isAODMode != isAODMode;
  }
}
