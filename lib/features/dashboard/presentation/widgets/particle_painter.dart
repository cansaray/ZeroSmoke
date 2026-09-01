import 'dart:math';
import 'package:flutter/material.dart';

class RadialParticlePainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;
  final Random random = Random();

  RadialParticlePainter({required this.animation, required this.color}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    
    for (int i = 0; i < 15; i++) {
      final double progress = (animation.value + (i / 15)) % 1.0;
      final double angle = (i * 24) * pi / 180;
      final double radius = progress * 40;
      final double opacity = 1.0 - progress;
      
      paint.color = color.withValues(alpha: opacity);
      
      final Offset offset = Offset(
        size.width / 2 + cos(angle) * radius,
        size.height / 2 + sin(angle) * radius,
      );
      
      canvas.drawCircle(offset, 1.5 * opacity, paint);
    }
  }

  @override
  bool shouldRepaint(covariant RadialParticlePainter oldDelegate) => true;
}
