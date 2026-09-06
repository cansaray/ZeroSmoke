import 'dart:math';
import 'package:flutter/material.dart';

class RadialParticlePainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  final Paint _particlePaint = Paint();

  RadialParticlePainter({required this.animation, required this.color}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;
    final double animVal = animation.value;

    for (int i = 0; i < 15; i++) {
      final double progress = (animVal + (i / 15)) % 1.0;
      final double angle = (i * 24) * pi / 180;
      final double radius = progress * 40;
      final double opacity = (1.0 - progress).clamp(0.0, 1.0);

      _particlePaint.color = color.withValues(alpha: opacity);

      final Offset offset = Offset(
        centerX + cos(angle) * radius,
        centerY + sin(angle) * radius,
      );

      canvas.drawCircle(offset, 1.5 * opacity, _particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant RadialParticlePainter oldDelegate) {
    return oldDelegate.animation.value != animation.value || oldDelegate.color != color;
  }
}
