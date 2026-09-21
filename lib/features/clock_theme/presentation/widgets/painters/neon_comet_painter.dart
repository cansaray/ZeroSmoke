import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.neonComet] theme.
class NeonCometPainter extends CustomPainter {
  final double hoursProgress;
  final double minutesProgress;
  final double secondsProgress;
  final double pulseValue;
  final Color secondsColor;
  final Color hoursColor;
  final Color minutesColor;
  final bool isAODMode;
  final bool is24HourFormat;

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
    this.pulseValue = 0.0,
    this.secondsColor = const Color(0xFF00E5FF),
    this.hoursColor = const Color(0xFF9D4EDD),
    this.minutesColor = const Color(0xFFFFFFFF),
    this.isAODMode = false,
    this.is24HourFormat = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2 - 10.0;
    if (maxRadius <= 0) return;

    final strokeWidth = math.max(5.0, maxRadius * 0.075);
    final secondRadius = maxRadius;

    _drawCometRing(
      canvas: canvas,
      center: center,
      radius: secondRadius,
      strokeWidth: strokeWidth,
      progress: secondsProgress,
      baseColor: secondsColor,
    );

    final arrowRadius = secondRadius - strokeWidth * 1.5;
    _drawMinuteGlassPointer(
      canvas: canvas,
      center: center,
      radius: arrowRadius,
      progress: minutesProgress,
      pulseVal: pulseValue,
    );

    final hourRadius = secondRadius - strokeWidth * 2.5;
    _drawHourGlassPointer(
      canvas: canvas,
      center: center,
      radius: hourRadius,
      progress: hoursProgress,
    );

    if (isAODMode) {
      _drawCardinalNumbers(canvas, center, secondRadius - strokeWidth - 14.0);
      _drawKineticMinute(
        canvas: canvas,
        center: center,
        radius: arrowRadius,
        progress: minutesProgress,
        accentColor: secondsColor,
      );
    }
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

    _trackPaint
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = strokeWidth * 0.85;
    canvas.drawCircle(center, radius, _trackPaint);

    final sweepAngle = clampedProgress * 2 * math.pi;
    const startAngle = -math.pi / 2;
    final endAngle = startAngle + sweepAngle;

    final rect = Rect.fromCircle(center: center, radius: radius);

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

    final headX = center.dx + radius * math.cos(endAngle);
    final headY = center.dy + radius * math.sin(endAngle);
    final headOffset = Offset(headX, headY);
    final headRadius = strokeWidth * 0.90;

    _glowHeadPaint.color = baseColor.withOpacity(0.90);
    canvas.drawCircle(headOffset, headRadius * 1.6, _glowHeadPaint);
    canvas.drawCircle(headOffset, headRadius * 0.65, _coreHeadPaint);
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
    
    _glassArrowFill.color = minutesColor.withOpacity(0.40);
    canvas.drawPath(path, _glassArrowFill);
    
    _glassArrowStroke.color = minutesColor.withOpacity(0.75);
    canvas.drawPath(path, _glassArrowStroke);

    _drawArrowText(
      canvas: canvas,
      center: center,
      radius: innerRadius - 12,
      angle: minuteAngle,
      text: ((progress * 60).floor() % 60).toString().padLeft(2, '0'),
      color: minutesColor,
    );

    _drawStarSparkle(canvas: canvas, tip: tip, pulseVal: pulseVal);
  }

  void _drawHourGlassPointer({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double progress,
  }) {
    // 12 saatlik tur için analog mantık
    final hourAngle = (progress * 24 % 12 / 12 * 2 * math.pi) - (math.pi / 2);

    const double arrowLength = 12.0;
    const double arrowWidth = 14.0; // Dakikadan daha kalın

    final tip = Offset(
      center.dx + radius * math.cos(hourAngle),
      center.dy + radius * math.sin(hourAngle),
    );

    final innerRadius = radius - arrowLength;
    final perpAngle = hourAngle + (math.pi / 2);

    final leftBase = Offset(
      center.dx + innerRadius * math.cos(hourAngle) + (arrowWidth / 2) * math.cos(perpAngle),
      center.dy + innerRadius * math.sin(hourAngle) + (arrowWidth / 2) * math.sin(perpAngle),
    );

    final rightBase = Offset(
      center.dx + innerRadius * math.cos(hourAngle) - (arrowWidth / 2) * math.cos(perpAngle),
      center.dy + innerRadius * math.sin(hourAngle) - (arrowWidth / 2) * math.sin(perpAngle),
    );

    final notchOffset = Offset(
      center.dx + (innerRadius + arrowLength * 0.25) * math.cos(hourAngle),
      center.dy + (innerRadius + arrowLength * 0.25) * math.sin(hourAngle),
    );

    final Path path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(leftBase.dx, leftBase.dy)
      ..lineTo(notchOffset.dx, notchOffset.dy)
      ..lineTo(rightBase.dx, rightBase.dy)
      ..close();

    canvas.drawShadow(path, Colors.black.withOpacity(0.50), 3.0, true);
    
    _glassArrowFill.color = hoursColor.withOpacity(0.40);
    canvas.drawPath(path, _glassArrowFill);
    
    _glassArrowStroke.color = hoursColor.withOpacity(0.75);
    canvas.drawPath(path, _glassArrowStroke);

    int hourVal = (progress * 24).floor() % 24;
    if (!is24HourFormat) {
      hourVal = hourVal % 12;
      if (hourVal == 0) hourVal = 12;
    }

    _drawArrowText(
      canvas: canvas,
      center: center,
      radius: innerRadius - 12,
      angle: hourAngle,
      text: hourVal.toString().padLeft(2, '0'),
      color: hoursColor,
    );
  }

  void _drawArrowText({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double angle,
    required String text,
    required Color color,
  }) {
    final x = center.dx + radius * math.cos(angle);
    final y = center.dy + radius * math.sin(angle);

    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 12.0,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    canvas.save();
    canvas.translate(x, y);
    // Metin düz okunsun
    textPainter.paint(canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));
    canvas.restore();
  }

  void _drawStarSparkle({
    required Canvas canvas,
    required Offset tip,
    required double pulseVal,
  }) {
    final double sparkleOpacity = 0.65 + 0.35 * math.sin(pulseVal * 4 * math.pi);
    final double flareSize = 5.5 + 2.5 * math.cos(pulseVal * 2 * math.pi);

    final Paint flarePaint = Paint()
      ..color = secondsColor.withOpacity(sparkleOpacity)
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
      Paint()..color = secondsColor.withOpacity(sparkleOpacity),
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
          color: hoursColor.withOpacity(0.35),
          fontSize: 14.0,
          fontWeight: FontWeight.w500,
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
    required Color accentColor,
  }) {
    final int currentMinute = ((progress * 60).round()) % 60;
    final double minuteAngle = (progress * 2 * math.pi) - (math.pi / 2);

    // Positioned immediately behind the pointer tip (inward along the angle, trailing the arrow)
    final double textRadius = radius - 26.0;
    final double x = center.dx + textRadius * math.cos(minuteAngle);
    final double y = center.dy + textRadius * math.sin(minuteAngle);

    final TextPainter textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    textPainter.text = TextSpan(
      text: currentMinute.toString().padLeft(2, '0'),
      style: TextStyle(
        color: accentColor,
        fontSize: 11.0,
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
  bool shouldRepaint(covariant NeonCometPainter oldDelegate) {
    return oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.minutesProgress != minutesProgress ||
        oldDelegate.pulseValue != pulseValue ||
        oldDelegate.secondsColor != secondsColor ||
        oldDelegate.hoursColor != hoursColor ||
        oldDelegate.minutesColor != minutesColor ||
        oldDelegate.is24HourFormat != is24HourFormat ||
        oldDelegate.isAODMode != isAODMode;
  }
}
