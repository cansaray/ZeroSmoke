import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Highly optimized [CustomPainter] for the [ClockThemeType.breathingPulse] theme.
class BreathingPulsePainter extends CustomPainter {
  final double pulseValue;
  final double secondsProgress;
  final double minutesProgress;
  final double hoursProgress;
  
  // Yeni 4 dinamik renk
  final Color clockLineColor;
  final Color secondTailColor;
  final Color minuteArrowColor;
  final Color innerTextColor;
  
  final bool isAODMode;
  final bool is24HourFormat;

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
    ..style = PaintingStyle.fill;

  final Paint _glassArrowStroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;

  BreathingPulsePainter({
    required this.pulseValue,
    required this.secondsProgress,
    required this.minutesProgress,
    required this.hoursProgress,
    this.clockLineColor = const Color(0xFF9D4EDD), // Default Quantum Purple
    this.secondTailColor = const Color(0xFF00F5D4), // Default Soft Aqua
    this.minuteArrowColor = Colors.white, // Default White
    this.innerTextColor = Colors.white, // Default White
    this.isAODMode = false,
    this.is24HourFormat = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseMaxRadius = math.min(size.width, size.height) / 2 - 14.0;
    if (baseMaxRadius <= 0) return;

    final pulseFactor = math.sin(pulseValue * 2 * math.pi);
    final outerPulseRadius = baseMaxRadius + (pulseFactor * 4.5);
    final glowOpacity = (0.35 + (pulseFactor + 1) * 0.3).clamp(0.2, 0.95);

    final ringWidth = math.max(5.0, baseMaxRadius * 0.08);

    _drawPulsingOuterRing(
      canvas: canvas,
      center: center,
      radius: outerPulseRadius,
      strokeWidth: ringWidth,
      progress: secondsProgress,
      glowOpacity: glowOpacity,
    );

    final arrowRadius = outerPulseRadius - ringWidth * 1.5;
    _drawMinuteGlassPointer(
      canvas: canvas,
      center: center,
      radius: arrowRadius,
      progress: minutesProgress,
      pulseVal: pulseValue,
    );

    final hourRadius = outerPulseRadius - ringWidth * 2.5;
    _drawHourGlassPointer(
      canvas: canvas,
      center: center,
      radius: hourRadius,
      progress: hoursProgress,
    );

    if (isAODMode) {
      _drawCardinalNumbers(canvas, center, outerPulseRadius - ringWidth - 14.0);
      _drawKineticMinute(
        canvas: canvas,
        center: center,
        radius: arrowRadius,
        progress: minutesProgress,
        accentColor: innerTextColor,
      );
    }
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
    final primaryLiquid = clockLineColor;
    final secondaryLiquid = secondTailColor;

    _trackPaint
      ..color = primaryLiquid.withOpacity(0.1) // Base track rengini clockLineColor'dan türettik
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
    
    _glassArrowFill.color = minuteArrowColor.withOpacity(0.40);
    canvas.drawPath(path, _glassArrowFill);
    
    _glassArrowStroke.color = minuteArrowColor.withOpacity(0.75);
    canvas.drawPath(path, _glassArrowStroke);

    _drawArrowText(
      canvas: canvas,
      center: center,
      radius: innerRadius - 12,
      angle: minuteAngle,
      text: ((progress * 60).floor() % 60).toString().padLeft(2, '0'),
      color: minuteArrowColor,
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
    
    _glassArrowFill.color = clockLineColor.withOpacity(0.40);
    canvas.drawPath(path, _glassArrowFill);
    
    _glassArrowStroke.color = clockLineColor.withOpacity(0.75);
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
      color: clockLineColor,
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
    // Metin her zaman düz okunacak şekilde rotasyonu iptal ediyoruz,
    // x ve y zaten açıyla hesaplandığı için oraya gelmiş olduk.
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
      ..color = secondTailColor.withOpacity(sparkleOpacity) // Parlaklığı secondTailColor ile uyumlu yaptık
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
      Paint()..color = secondTailColor.withOpacity(sparkleOpacity),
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
          color: innerTextColor.withOpacity(0.35),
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
  bool shouldRepaint(covariant BreathingPulsePainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue ||
        oldDelegate.secondsProgress != secondsProgress ||
        oldDelegate.minutesProgress != minutesProgress ||
        oldDelegate.isAODMode != isAODMode ||
        oldDelegate.clockLineColor != clockLineColor ||
        oldDelegate.secondTailColor != secondTailColor ||
        oldDelegate.minuteArrowColor != minuteArrowColor ||
        oldDelegate.innerTextColor != innerTextColor ||
        oldDelegate.is24HourFormat != is24HourFormat;
  }
}
